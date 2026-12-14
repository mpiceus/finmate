import logging
from contextlib import AsyncExitStack, asynccontextmanager
from time import monotonic
from typing import Protocol

import httpx

from .clients.common import (
    TEMPORARY, Budget, Failure, ProviderError, provider_http_client, request_deadline, request_id,
)
from .clients.gemini import GEMINI_RESPONSE_BYTES, GeminiClient
from .clients.ocr_space import OCR_RESPONSE_BYTES, OCRSpaceClient
from .config import Settings
from .errors import ApiError
from .extraction import extract_candidates
from .image_validation import ValidatedImage
from .preprocessing import normalize_ocr, redact_for_gemini
from .schemas import ScanContext, ScanResult
from .validation import reconcile

logger = logging.getLogger("finmate_ai.pipeline")


class ScanPipeline(Protocol):
    async def __call__(self, image: ValidatedImage, context: ScanContext) -> ScanResult: ...


async def unavailable_pipeline(image: ValidatedImage, context: ScanContext) -> ScanResult:
    raise ApiError(503, "AI_UNAVAILABLE", "Scan providers are disabled or not configured.")


def _mapped_error(stage: str, failure: Failure) -> ApiError:
    if failure == Failure.TIMEOUT:
        return ApiError(503, "AI_TIMEOUT", "The scan did not finish within the time limit.")
    if failure == Failure.RATE_LIMIT:
        return ApiError(503, "PROVIDER_RATE_LIMITED", "The scan provider is currently rate limited.")
    if stage == "ocr" and failure == Failure.UNREADABLE:
        return ApiError(422, "OCR_UNREADABLE", "No readable transaction text was found.")
    if failure in {Failure.INVALID_RESPONSE, Failure.INVALID_JSON, Failure.SCHEMA, Failure.SAFETY}:
        return ApiError(503, "AI_BAD_RESPONSE", "The scan provider did not return a usable response.")
    if stage == "ocr":
        return ApiError(503, "OCR_PROVIDER_UNAVAILABLE", "The text recognition provider is unavailable.")
    return ApiError(503, "GEMINI_PROVIDER_UNAVAILABLE", "The extraction provider is unavailable.")


def _stage_log(stage: str, started: float, budget: Budget, error: Failure | None = None) -> None:
    logger.info(
        "request_id=%s stage=%s duration_ms=%.1f status=%s error_code=%s retries=%d",
        request_id.get(), stage, (monotonic() - started) * 1000, "error" if error else "ok",
        error.value if error else "-", budget.retries,
    )


class ExtractionPipeline:
    def __init__(self, settings: Settings, ocr: OCRSpaceClient, gemini: GeminiClient):
        self.settings = settings
        self.ocr = ocr
        self.gemini = gemini

    async def __call__(self, image: ValidatedImage, context: ScanContext) -> ScanResult:
        total = request_deadline.get()
        if total is None:
            total = monotonic() + self.settings.ai_request_timeout
        started = monotonic()
        ocr_budget = Budget(min(total, started + self.settings.ocr_space_timeout))
        try:
            ocr_result = await ocr_budget.run(lambda remaining: self.ocr.recognize(image, remaining))
            text = redact_for_gemini(normalize_ocr(ocr_result.text))
            if not text or not any(char.isalnum() for char in text.replace("[redacted]", "").replace("[redacted label]", "")):
                raise ProviderError(Failure.UNREADABLE)
        except ProviderError as error:
            _stage_log("ocr", started, ocr_budget, error.kind)
            raise _mapped_error("ocr", error.kind) from None
        _stage_log("ocr", started, ocr_budget)
        logger.info("request_id=%s stage=ocr_metadata raw_chars=%d raw_lines=%d sanitized_chars=%d sanitized_lines=%d partial=%s category_count=%d",
                    request_id.get(), len(ocr_result.text), len(ocr_result.text.splitlines()), len(text),
                    len(text.splitlines()), ocr_result.partial, len(context.categories))

        candidates = extract_candidates(text, context)
        started = monotonic()
        gemini_budget = Budget(min(total, started + self.settings.gemini_timeout))
        try:
            draft = await gemini_budget.run(lambda remaining: self.gemini.extract(text, context, remaining))
        except ProviderError as error:
            _stage_log("gemini", started, gemini_budget, error.kind)
            if monotonic() >= total:
                raise _mapped_error("gemini", Failure.TIMEOUT) from None
            if error.kind not in TEMPORARY:
                raise _mapped_error("gemini", error.kind) from None
            try:
                return reconcile(text, candidates, None, context, ocr_partial=ocr_result.partial)
            except ApiError:
                raise _mapped_error("gemini", error.kind) from None
        _stage_log("gemini", started, gemini_budget)
        logger.info("request_id=%s stage=gemini_fields amount=%s date=%s observed_date=%s note=%s category=%s",
                    request_id.get(), draft.amount is not None, draft.transaction_date is not None,
                    draft.observed_date is not None, draft.note is not None, draft.category_key is not None)

        result = reconcile(text, candidates, draft, context, ocr_partial=ocr_result.partial)
        if monotonic() >= total:
            raise _mapped_error("gemini", Failure.TIMEOUT)
        return result


@asynccontextmanager
async def provider_pipeline(
    settings: Settings, *, ocr_transport: httpx.AsyncBaseTransport | None = None,
    gemini_transport: httpx.AsyncBaseTransport | None = None,
):
    if not settings.ai_provider_calls_enabled or not (
        settings.ocr_space_api_key.get_secret_value().strip()
        and settings.gemini_api_key.get_secret_value().strip()
        and settings.gemini_model.strip()
    ):
        yield unavailable_pipeline
        return

    async with AsyncExitStack() as stack:
        ocr_http = await stack.enter_async_context(provider_http_client(OCR_RESPONSE_BYTES, ocr_transport))
        gemini_http = await stack.enter_async_context(provider_http_client(GEMINI_RESPONSE_BYTES, gemini_transport))
        ocr = OCRSpaceClient(ocr_http, settings.ocr_space_api_key.get_secret_value(), settings.ocr_space_engine)
        gemini = GeminiClient(gemini_http, settings.gemini_api_key.get_secret_value(), settings.gemini_model)
        stack.push_async_callback(gemini.aclose)
        yield ExtractionPipeline(settings, ocr, gemini)
