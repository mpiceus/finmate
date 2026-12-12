import asyncio
import logging

import httpx
import pytest
from fastapi.testclient import TestClient
from pydantic import SecretStr

from app.clients.common import provider_http_client
from app.clients.gemini import GEMINI_RESPONSE_BYTES, GeminiClient
from app.clients.ocr_space import OCR_RESPONSE_BYTES, OCRSpaceClient
from app.image_validation import ValidatedImage
from app.main import create_app
from app.pipeline import ExtractionPipeline
from app.schemas import ScanContext, ScanResponse

from .conftest import SCAN_URL, image_bytes, multipart
from .synthetic import BIDV_TEXT, CATEGORIES, draft, gemini_body, ocr_body


@pytest.fixture
def enabled(settings):
    return settings.model_copy(update={
        "ai_provider_calls_enabled": True,
        "ocr_space_api_key": SecretStr("synthetic-ocr-key"),
        "gemini_api_key": SecretStr("synthetic-gemini-key"),
    })


def post(settings, auth, context, ocr_handler, gemini_handler, *, image=None, request_id="cp2-fixture"):
    with TestClient(create_app(
        settings, ocr_transport=httpx.MockTransport(ocr_handler), gemini_transport=httpx.MockTransport(gemini_handler)
    )) as client:
        return client.post(
            SCAN_URL, headers={**auth, "X-Request-ID": request_id},
            files=multipart(image_bytes() if image is None else image, context),
        )


def test_app_full_pipeline_and_safe_logs(enabled, authorization, context, caplog):
    context["categories"] = CATEGORIES
    seen = []
    async def ocr(req):
        seen.append("ocr")
        return httpx.Response(200, json=ocr_body(BIDV_TEXT))
    async def gemini(req):
        seen.append("gemini")
        content = (await req.aread()).decode()
        for marker in ("000000000111", "SYNREF-000001", "0901234567", "synthetic@example.invalid", "Khách Tổng Hợp"):
            assert marker not in content
        assert "174.540,50" in content
        return httpx.Response(200, json=gemini_body(draft()))
    with caplog.at_level(logging.DEBUG):
        response = post(enabled, authorization, context, ocr, gemini)
    assert response.status_code == 200 and seen == ["ocr", "gemini"]
    assert response.json() == {
        "request_id": "cp2-fixture", "requires_confirmation": True,
        "extracted": {
            "amount": "174540.50", "currency": "VND", "transaction_date": "2026-10-04T10:12:58Z",
            "observed_date": "2026-10-04", "note": "Bữa trưa nhóm A",
        },
        "classification": {"transaction_type": "EXPENSE", "category_key": "synthetic-meal", "reason_code": None},
        "missing_fields": [], "warnings": [],
    }
    ScanResponse.model_validate_json(response.content)
    assert "stage=ocr" in caplog.text and "stage=gemini" in caplog.text and "request_id=cp2-fixture" in caplog.text
    for marker in ("synthetic-ocr-key", "synthetic-gemini-key", "Bữa trưa nhóm A", "174.540,50", "synthetic@example.invalid"):
        assert marker not in caplog.text


def test_invalid_gemini_body_cannot_leak_into_logs_or_response(enabled, authorization, context, caplog):
    marker = "synthetic-upstream-sensitive-marker"
    with caplog.at_level(logging.DEBUG):
        response = post(enabled, authorization, context, lambda _: httpx.Response(200, json=ocr_body(BIDV_TEXT)),
                        lambda _: httpx.Response(200, json=gemini_body(raw="{" + marker)))
    assert response.status_code == 503 and response.json()["code"] == "AI_BAD_RESPONSE"
    assert marker not in caplog.text + response.text


def test_partial_with_ocr_partial_and_temporary_gemini_failure(enabled, authorization, context, caplog):
    hits = []
    def unavailable(_):
        hits.append(1)
        return httpx.Response(503, content=b"private upstream diagnostic")
    with caplog.at_level(logging.INFO):
        response = post(
            enabled, authorization, context,
            lambda _: httpx.Response(200, json=ocr_body(BIDV_TEXT, OCRExitCode=2)), unavailable,
        )
    body = response.json()
    assert response.status_code == 200 and len(hits) == 2
    assert body["extracted"]["amount"] == "174540.50"
    assert body["classification"]["transaction_type"] == "UNKNOWN"
    assert body["classification"]["category_key"] is None
    assert {"OCR_PARTIAL_RESULT", "AI_CLASSIFICATION_UNAVAILABLE"} <= set(body["warnings"])
    assert body["requires_confirmation"] is True
    assert "private upstream diagnostic" not in response.text + caplog.text
    assert "retries=1" in caplog.text


@pytest.mark.parametrize(("status", "code"), [
    (200, "OCR_UNREADABLE"), (401, "OCR_PROVIDER_UNAVAILABLE"), (429, "PROVIDER_RATE_LIMITED"),
    (503, "OCR_PROVIDER_UNAVAILABLE"),
])
def test_ocr_failure_never_calls_gemini(enabled, authorization, context, status, code):
    def unexpected(_):
        pytest.fail("Gemini must not run")
    response = post(enabled, authorization, context, lambda _: httpx.Response(status, json=ocr_body()), unexpected)
    assert response.status_code == (422 if status == 200 else 503)
    assert response.json()["code"] == code


@pytest.mark.parametrize(("status", "code"), [
    (400, "AI_BAD_RESPONSE"), (403, "GEMINI_PROVIDER_UNAVAILABLE"), (429, "PROVIDER_RATE_LIMITED"),
])
def test_permanent_gemini_error_is_not_partial(enabled, authorization, context, status, code):
    response = post(
        enabled, authorization, context, lambda _: httpx.Response(200, json=ocr_body(BIDV_TEXT)),
        lambda _: httpx.Response(status, content=b"secret synthetic diagnostic"),
    )
    assert response.status_code == 503 and response.json()["code"] == code
    assert "secret synthetic diagnostic" not in response.text


def test_temporary_gemini_failure_with_no_reliable_fields_is_error(enabled, authorization, context):
    response = post(
        enabled, authorization, context, lambda _: httpx.Response(200, json=ocr_body("Không có chứng từ")),
        lambda _: httpx.Response(503),
    )
    assert response.status_code == 503 and response.json()["code"] == "GEMINI_PROVIDER_UNAVAILABLE"


@pytest.mark.parametrize(("invalid", "status"), [("token", 401), ("image", 415), ("context", 422)])
def test_invalid_request_never_calls_provider(enabled, authorization, context, invalid, status):
    def unexpected(_):
        pytest.fail("Provider called for invalid request")
    response = post(
        enabled, {} if invalid == "token" else authorization, "{broken" if invalid == "context" else context,
        unexpected, unexpected, image=b"not an image" if invalid == "image" else None,
    )
    assert response.status_code == status


def test_disabled_gate_with_credentials_never_calls_provider(enabled, authorization, context):
    enabled.ai_provider_calls_enabled = False
    def unexpected(_):
        pytest.fail("Gate must prevent provider calls")
    response = post(enabled, authorization, context, unexpected, unexpected)
    assert response.status_code == 503 and response.json()["code"] == "AI_UNAVAILABLE"


def test_request_deadline_binds_both_provider_attempts(enabled, authorization, context):
    enabled.ai_request_timeout = 0.45
    enabled.ocr_space_timeout = 3
    gemini_calls = []
    async def ocr(_):
        await asyncio.sleep(0.20)
        return httpx.Response(200, json=ocr_body(BIDV_TEXT))
    async def gemini(request):
        gemini_calls.append(request.extensions["timeout"]["read"])
        await asyncio.sleep(2)
    response = post(enabled, authorization, context, ocr, gemini)
    assert response.status_code == 503 and response.json()["code"] in {"AI_UNAVAILABLE", "AI_TIMEOUT"}
    assert len(gemini_calls) == 1 and 0 < gemini_calls[0] < 0.25


def test_ocr_stage_deadline_maps_safe_timeout(enabled, authorization, context):
    enabled.ocr_space_timeout = 0.08
    async def slow(_):
        await asyncio.sleep(2)
    response = post(enabled, authorization, context, slow, slow)
    assert response.status_code == 503 and response.json()["code"] == "AI_TIMEOUT"


def test_cancellation_propagates_without_retry(enabled, context):
    async def run():
        started = asyncio.Event()
        released = asyncio.Event()
        hits = []
        async def cancel_me(_):
            hits.append(1)
            started.set()
            try:
                await asyncio.sleep(5)
            finally:
                released.set()

        async with provider_http_client(OCR_RESPONSE_BYTES, httpx.MockTransport(cancel_me)) as ocr_http:
            async with provider_http_client(GEMINI_RESPONSE_BYTES, httpx.MockTransport(cancel_me)) as gemini_http:
                gemini = GeminiClient(gemini_http, "synthetic-key", "gemini-fixture")
                try:
                    pipeline = ExtractionPipeline(enabled, OCRSpaceClient(ocr_http, "synthetic-key"), gemini)
                    task = asyncio.create_task(pipeline(ValidatedImage(b"synthetic", "image/png"), ScanContext.model_validate(context)))
                    await started.wait()
                    task.cancel()
                    with pytest.raises(asyncio.CancelledError):
                        await task
                    assert released.is_set() and len(hits) == 1
                finally:
                    await gemini.aclose()
    asyncio.run(run())
