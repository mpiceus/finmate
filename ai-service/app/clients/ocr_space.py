import json
from dataclasses import dataclass, field

import httpx
from pydantic import BaseModel, ConfigDict, Field, StrictBool, StrictInt, StrictStr, ValidationError

from .common import Failure, ProviderError, http_failure
from ..image_validation import ValidatedImage

OCR_URL = "https://api.ocr.space/parse/image"
OCR_RESPONSE_BYTES = 262_144
MAX_OCR_CHARS = 24_000


class _Page(BaseModel):
    model_config = ConfigDict(hide_input_in_errors=True)
    ParsedText: StrictStr | None
    FileParseExitCode: StrictInt | StrictStr = 1


class _Payload(BaseModel):
    model_config = ConfigDict(hide_input_in_errors=True)
    IsErroredOnProcessing: StrictBool
    OCRExitCode: StrictInt | StrictStr | None = None
    ParsedResults: list[_Page] | None = Field(default=None, max_length=32)


@dataclass(frozen=True)
class OCRResult:
    text: str = field(repr=False)
    partial: bool = False


class OCRSpaceClient:
    def __init__(self, http: httpx.AsyncClient, api_key: str, engine: int = 2):
        self.http = http
        self._api_key = api_key
        self.engine = engine

    async def recognize(self, image: ValidatedImage, timeout: float) -> OCRResult:
        suffix = "png" if image.media_type == "image/png" else "jpg"
        try:
            response = await self.http.post(
                OCR_URL,
                headers={"apikey": self._api_key},
                files={"file": (f"scan.{suffix}", image.content, image.media_type)},
                data={"OCREngine": str(self.engine), "language": "auto" if self.engine in (2, 3) else "eng"},
                timeout=timeout,
            )
        except httpx.TimeoutException:
            raise ProviderError(Failure.TIMEOUT) from None
        except httpx.TransportError:
            raise ProviderError(Failure.CONNECTION) from None
        if response.status_code >= 300:
            raise http_failure(response.status_code)
        if len(response.content) > OCR_RESPONSE_BYTES:
            raise ProviderError(Failure.INVALID_RESPONSE)
        try:
            raw = response.json()
        except (json.JSONDecodeError, UnicodeError, RecursionError):
            raise ProviderError(Failure.INVALID_JSON) from None
        try:
            payload = _Payload.model_validate(raw)
        except ValidationError:
            raise ProviderError(Failure.SCHEMA) from None
        code = None if payload.OCRExitCode is None else str(payload.OCRExitCode)
        if code in (None, "1", "2") and not payload.IsErroredOnProcessing and "ParsedResults" not in payload.model_fields_set:
            raise ProviderError(Failure.SCHEMA)
        if code not in (None, "1", "2", "3", "4"):
            raise ProviderError(Failure.INVALID_RESPONSE)
        pages = payload.ParsedResults or []
        if any(str(p.FileParseExitCode) not in ("0", "1", "-10", "-20", "-30", "-99") for p in pages):
            raise ProviderError(Failure.INVALID_RESPONSE)
        texts = [p.ParsedText.strip() for p in pages if str(p.FileParseExitCode) == "1" and p.ParsedText and p.ParsedText.strip()]
        partial = code == "2" or len(texts) != len(pages)

        if payload.IsErroredOnProcessing or code in ("3", "4"):
            hint = repr((raw.get("ErrorMessage"), raw.get("ErrorDetails"))).lower()
            if any(x in hint for x in ("api key", "apikey", "unauthoriz", "invalid key")):
                raise ProviderError(Failure.CONFIG)
            if any(x in hint for x in ("quota", "rate limit", "limit exceeded", "maximum number of requests")):
                raise ProviderError(Failure.RATE_LIMIT)
            if any(x in hint for x in ("temporar", "overload", "try again", "unavailable")):
                raise ProviderError(Failure.SERVER)
            if "timeout" in hint or "timed out" in hint:
                raise ProviderError(Failure.TIMEOUT)
            if code == "4" or (code == "3" and texts) or (not partial and texts):
                raise ProviderError(Failure.INVALID_RESPONSE)
            partial = True

        if not texts:
            if any(str(p.FileParseExitCode) == "-20" for p in pages):
                raise ProviderError(Failure.TIMEOUT)
            if any(str(p.FileParseExitCode) == "-99" for p in pages):
                raise ProviderError(Failure.INVALID_RESPONSE)
            raise ProviderError(Failure.UNREADABLE)
        text = "\n".join(texts)
        return OCRResult(text[:MAX_OCR_CHARS], partial or len(text) > MAX_OCR_CHARS)
