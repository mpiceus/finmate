import asyncio
from collections.abc import AsyncGenerator
from time import monotonic
from typing import Annotated

from fastapi import APIRouter, Depends, Request
from python_multipart.multipart import parse_options_header
from starlette.concurrency import run_in_threadpool
from starlette.datastructures import FormData, UploadFile
from starlette.formparsers import MultiPartException, MultiPartParser
from starlette.requests import ClientDisconnect

from .auth import require_internal_token
from .errors import ApiError, ErrorResponse, validation_error
from .clients.common import request_deadline, request_id
from .image_validation import validate_image
from .schemas import MAX_CONTEXT_BYTES, HealthResponse, ScanContext, ScanResponse, ScanResult

SCAN_PATH = "/internal/v1/transactions/scan"
MULTIPART_OVERHEAD_BYTES = 16_384
router = APIRouter()


class ScanMultipartParser(MultiPartParser):
    complete = False

    def on_part_end(self) -> None:
        if self._current_part.file is None:
            self._current_part.data.decode("utf-8")
        super().on_part_end()

    def on_end(self) -> None:
        self.complete = True


async def limited_body(
    request: Request, max_bytes: int, parser: ScanMultipartParser
) -> AsyncGenerator[bytes, None]:
    total = 0
    async for chunk in request.stream():
        total += len(chunk)
        if total > max_bytes:
            raise ApiError(413, "REQUEST_TOO_LARGE", "The multipart body exceeds the size limit.")
        if chunk:
            yield chunk
    if not parser.complete:
        # Raise inside the parser's cleanup scope, even if it opened a partial file.
        raise MultiPartException("Missing closing multipart boundary.")


async def parse_upload(request: Request, max_image_bytes: int) -> FormData:
    media_type, options = parse_options_header(request.headers.get("content-type"))
    if media_type != b"multipart/form-data":
        raise ApiError(415, "UNSUPPORTED_MEDIA_TYPE", "Expected multipart/form-data.")
    if not 0 < len(options.get(b"boundary", b"")) <= 70:
        raise validation_error("body", "A valid multipart boundary is required.")
    if options.get(b"charset", b"utf-8").lower() != b"utf-8":
        raise validation_error("context", "The multipart charset must be UTF-8.")

    max_body_bytes = max_image_bytes + MAX_CONTEXT_BYTES + MULTIPART_OVERHEAD_BYTES
    lengths = request.headers.getlist("content-length")
    if lengths:
        raw_length = lengths[0]
        if len(lengths) != 1 or not raw_length.isascii() or not raw_length.isdecimal():
            raise validation_error("body", "Invalid Content-Length.")
        length = raw_length.lstrip("0") or "0"
        if len(length) > len(str(max_body_bytes)) or int(length) > max_body_bytes:
            raise ApiError(413, "REQUEST_TOO_LARGE", "The multipart body exceeds the size limit.")

    # The parser owns uploaded files during parse. Only feed it capped chunks.
    async def stream() -> AsyncGenerator[bytes, None]:
        async for chunk in limited_body(request, max_body_bytes, parser):
            yield chunk

    parser = ScanMultipartParser(
        request.headers, stream(), max_files=1, max_fields=1, max_part_size=MAX_CONTEXT_BYTES
    )
    try:
        return await parser.parse()
    except (MultiPartException, ClientDisconnect, UnicodeError):
        raise validation_error(
            "body", "Expected a complete multipart body with one image and one context field."
        ) from None


async def scan(request: Request) -> ScanResponse:
    settings = request.app.state.settings
    form = await parse_upload(request, settings.ai_max_image_bytes)
    try:
        if len(form.multi_items()) != 2 or set(form) != {"image", "context"}:
            raise validation_error("body", "Supply exactly one image file and one context field.")
        upload = form["image"]
        if not isinstance(upload, UploadFile):
            raise validation_error("image", "image must be a multipart file.")
        context_json = form["context"]
        if not isinstance(context_json, str):
            raise validation_error("context", "context must be a JSON text field.")
        try:
            if len(context_json.encode("utf-8")) > MAX_CONTEXT_BYTES:
                raise ValueError("Context exceeds the UTF-8 byte limit.")
            context = ScanContext.model_validate_json(context_json)
        except (UnicodeError, ValueError):
            raise validation_error("context", "Context JSON does not match the scan schema.") from None

        request.state.image_size = upload.size
        if upload.size is not None and upload.size > settings.ai_max_image_bytes:
            raise ApiError(413, "IMAGE_TOO_LARGE", "The image exceeds the byte limit.")
        content = await upload.read(settings.ai_max_image_bytes + 1)
        if len(content) > settings.ai_max_image_bytes:
            raise ApiError(413, "IMAGE_TOO_LARGE", "The image exceeds the byte limit.")
    finally:
        await form.close()

    image = await run_in_threadpool(validate_image, content, settings.ai_max_image_pixels)
    result = ScanResult.model_validate(await request.app.state.pipeline(image, context))
    classification = result.classification
    if classification.category_key is not None and not any(
        category.key == classification.category_key and category.type == classification.transaction_type
        for category in context.categories
    ):
        raise ValueError("Pipeline returned a category outside the supplied context.")
    return ScanResponse(request_id=request.state.request_id, **result.model_dump())


@router.get("/health", tags=["health"])
async def health() -> HealthResponse:
    return HealthResponse()


context_schema = ScanContext.model_json_schema()
context_schema["properties"]["categories"]["items"] = context_schema.pop("$defs")["CategoryContext"]


@router.post(
    SCAN_PATH,
    tags=["internal"],
    dependencies=[Depends(require_internal_token)],
    responses={status: {"model": ErrorResponse} for status in (401, 413, 415, 422, 500, 503)},
    openapi_extra={
        "parameters": [{
            "name": "X-Request-ID",
            "in": "header",
            "required": False,
            "schema": {"type": "string", "maxLength": 64, "pattern": "^[A-Za-z0-9][A-Za-z0-9._-]{0,63}$"},
        }],
        "requestBody": {
            "required": True,
            "content": {
                "multipart/form-data": {
                    "schema": {
                        "type": "object",
                        "additionalProperties": False,
                        "required": ["image", "context"],
                        "properties": {
                            "image": {
                                "type": "string",
                                "format": "binary",
                                "description": "A single JPEG or PNG image.",
                            },
                            "context": {
                                "type": "string",
                                "description": "UTF-8 JSON text matching the ScanContext schema.",
                                "contentMediaType": "application/json",
                                "contentSchema": context_schema,
                            },
                        },
                    },
                },
            },
        },
    },
)
async def scan_transaction(request: Request) -> ScanResponse:
    # With no File/Form parameters, FastAPI resolves authentication before we read
    # the receive channel or create a multipart parser.
    timeout = request.app.state.settings.ai_request_timeout
    deadline_token = request_deadline.set(monotonic() + timeout)
    id_token = request_id.set(request.state.request_id)
    try:
        return await asyncio.wait_for(scan(request), timeout)
    except asyncio.TimeoutError:
        raise ApiError(503, "AI_UNAVAILABLE", "The scan did not finish within the time limit.") from None
    finally:
        request_id.reset(id_token)
        request_deadline.reset(deadline_token)
