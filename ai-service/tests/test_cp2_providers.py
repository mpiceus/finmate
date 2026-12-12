import asyncio
import json
from time import monotonic

import httpx
import pytest

from app.clients.common import Budget, Failure, ProviderError, provider_http_client
from app.clients.gemini import GEMINI_RESPONSE_BYTES, GEMINI_URL, GeminiClient
from app.clients.ocr_space import OCR_RESPONSE_BYTES, OCR_URL, OCRSpaceClient
from app.image_validation import ValidatedImage
from app.schemas import ScanContext

from .synthetic import BIDV_TEXT, CATEGORIES, draft, gemini_body, ocr_body

IMAGE = ValidatedImage(b"synthetic", "image/png")
CONTEXT = ScanContext(locale="vi-VN", timezone="Asia/Ho_Chi_Minh", categories=CATEGORIES)


async def ocr(handler, budget=1.0):
    async with provider_http_client(OCR_RESPONSE_BYTES, httpx.MockTransport(handler)) as http:
        client = OCRSpaceClient(http, "synthetic-ocr-key")
        return await Budget(monotonic() + budget).run(lambda remaining: client.recognize(IMAGE, remaining))


async def gemini(handler, budget=1.0):
    async with provider_http_client(GEMINI_RESPONSE_BYTES, httpx.MockTransport(handler)) as http:
        client = GeminiClient(http, "synthetic-gemini-key", "gemini-fixture")
        try:
            return await Budget(monotonic() + budget).run(lambda remaining: client.extract(BIDV_TEXT, CONTEXT, remaining))
        finally:
            await client.aclose()


def test_ocr_protocol_and_pages():
    async def handler(request):
        assert str(request.url) == OCR_URL and request.method == "POST"
        assert request.headers["apikey"] == "synthetic-ocr-key"
        assert "synthetic-ocr-key" not in str(request.url)
        body = await request.aread()
        assert b'name="file"; filename="scan.png"' in body and b'name="OCREngine"\r\n\r\n2' in body
        assert request.extensions["timeout"]["read"] <= 1
        return httpx.Response(200, json=ocr_body("một", "hai"))
    result = asyncio.run(ocr(handler))
    assert result.text == "một\nhai" and not result.partial


def test_ocr_partial_null_failed_page():
    result = asyncio.run(ocr(lambda _: httpx.Response(200, json=ocr_body(
        OCRExitCode="2", ParsedResults=[
            {"FileParseExitCode": 1, "ParsedText": "synthetic OCR text"},
            {"FileParseExitCode": -10, "ParsedText": None},
        ],
    ))))
    assert result.partial and result.text == "synthetic OCR text"


@pytest.mark.parametrize(("response", "code"), [
    (httpx.Response(200, json=ocr_body()), Failure.UNREADABLE),
    (httpx.Response(200, json=ocr_body("   ")), Failure.UNREADABLE),
    (httpx.Response(200, content=b"{broken"), Failure.INVALID_JSON),
    (httpx.Response(200, json={"IsErroredOnProcessing": "false"}), Failure.SCHEMA),
    (httpx.Response(200, json={"IsErroredOnProcessing": False, "OCRExitCode": "1"}), Failure.SCHEMA),
    (httpx.Response(200, json=ocr_body(ParsedResults="oops")), Failure.SCHEMA),
    (httpx.Response(403), Failure.CONFIG),
    (httpx.Response(429), Failure.RATE_LIMIT),
    (httpx.Response(200, json=ocr_body(IsErroredOnProcessing=True, OCRExitCode=4, ErrorMessage=["Invalid API key"])), Failure.CONFIG),
    (httpx.Response(200, json=ocr_body(IsErroredOnProcessing=True, OCRExitCode=4, ErrorMessage=["Quota exceeded"])), Failure.RATE_LIMIT),
    (httpx.Response(200, json=ocr_body(IsErroredOnProcessing=True, OCRExitCode=4)), Failure.INVALID_RESPONSE),
    (httpx.Response(200, content=b"A" * (OCR_RESPONSE_BYTES + 1)), Failure.INVALID_RESPONSE),
])
def test_ocr_failures_never_retry(response, code):
    attempts = []
    def handler(request):
        attempts.append(request)
        return response
    with pytest.raises(ProviderError) as error:
        asyncio.run(ocr(handler))
    assert error.value.kind is code and len(attempts) == 1


def test_ocr_text_limit():
    result = asyncio.run(ocr(lambda _: httpx.Response(200, json=ocr_body("x" * 30_000))))
    assert result.partial and len(result.text) == 24_000


def test_gemini_sdk_sends_only_structured_request():
    async def handler(request):
        assert str(request.url).startswith(GEMINI_URL + "/")
        assert "/models/gemini-fixture:generateContent" in request.url.path
        assert request.headers["x-goog-api-key"] == "synthetic-gemini-key"
        assert "synthetic-gemini-key" not in str(request.url)
        assert request.extensions["timeout"]["read"] <= 1
        body = json.loads(await request.aread())
        config = body["generationConfig"]
        assert config["responseMimeType"] == "application/json"
        assert config["responseJsonSchema"]["properties"]["amount"]
        assert config["maxOutputTokens"] == 1024
        assert not any(key in body for key in ("tools", "toolConfig"))
        payload = json.loads(body["contents"][0]["parts"][0]["text"])
        assert payload["categories"] == CATEGORIES
        assert "untrusted" in body["systemInstruction"]["parts"][0]["text"]
        return httpx.Response(200, json=gemini_body(draft()))
    result = asyncio.run(gemini(handler))
    assert result.amount == "174540.50" and result.category_key == "synthetic-meal"


@pytest.mark.parametrize(("reply", "kind"), [
    (httpx.Response(200, json=gemini_body(raw="{broken")), Failure.INVALID_JSON),
    (httpx.Response(200, json=gemini_body(draft(amount=42))), Failure.SCHEMA),
    (httpx.Response(200, json=gemini_body({"amount": None})), Failure.SCHEMA),
    (httpx.Response(200, json=gemini_body(draft(requires_confirmation=False))), Failure.SCHEMA),
    (httpx.Response(200, json=gemini_body(draft(), reason="SAFETY")), Failure.SAFETY),
    (httpx.Response(200, json={"promptFeedback": {"blockReason": "SAFETY"}}), Failure.SAFETY),
    (httpx.Response(200, json=gemini_body(raw="x" * 9000)), Failure.INVALID_RESPONSE),
    (httpx.Response(200, content=b"x" * (GEMINI_RESPONSE_BYTES + 1)), Failure.INVALID_RESPONSE),
    (httpx.Response(200, json=gemini_body(draft(), reason="MAX_TOKENS")), Failure.INVALID_RESPONSE),
    (httpx.Response(200, content=b"broken json"), Failure.INVALID_JSON),
    (httpx.Response(429), Failure.RATE_LIMIT),
    (httpx.Response(401), Failure.CONFIG),
])
def test_gemini_failure_mapping(reply, kind, caplog):
    attempts = []
    def handler(request):
        attempts.append(request)
        return reply
    with pytest.raises(ProviderError) as error:
        asyncio.run(gemini(handler))
    assert error.value.kind is kind and len(attempts) == 1
    assert "synthetic-gemini-key" not in caplog.text and BIDV_TEXT not in caplog.text


@pytest.mark.parametrize("provider", [ocr, gemini])
@pytest.mark.parametrize("kind", [Failure.SERVER, Failure.CONNECTION, Failure.TIMEOUT])
def test_transient_failures_retry_only_once(provider, kind):
    attempts = []
    def handler(request):
        attempts.append(request)
        if kind is Failure.CONNECTION:
            raise httpx.ConnectError("SYNTHETIC ERROR BODY", request=request)
        if kind is Failure.TIMEOUT:
            raise httpx.ReadTimeout("SYNTHETIC ERROR BODY", request=request)
        return httpx.Response(503, content=b"SYNTHETIC ERROR BODY")
    with pytest.raises(ProviderError) as error:
        asyncio.run(provider(handler))
    assert error.value.kind is kind and len(attempts) == 2
    assert "SYNTHETIC" not in str(error.value)


@pytest.mark.parametrize("provider", [ocr, gemini])
def test_deadline_prevents_retry_and_cancels_transport(provider):
    attempts = []
    cancelled = []
    async def handler(request):
        attempts.append(request)
        try:
            await asyncio.sleep(1)
        finally:
            cancelled.append(True)
    with pytest.raises(ProviderError) as error:
        asyncio.run(provider(handler, budget=0.06))
    assert error.value.kind is Failure.TIMEOUT and len(attempts) <= 1
    # SDK request preparation counts against the budget as well.
    assert len(cancelled) == len(attempts)


def test_bound_stream_without_content_length():
    class OverLimit(httpx.AsyncByteStream):
        async def __aiter__(self):
            yield b"a" * OCR_RESPONSE_BYTES
            yield b"b"
    with pytest.raises(ProviderError) as error:
        asyncio.run(ocr(lambda _: httpx.Response(200, stream=OverLimit())))
    assert error.value.kind is Failure.INVALID_RESPONSE
