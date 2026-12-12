import json
from io import BytesIO
from unittest.mock import AsyncMock, patch

import httpx

import pytest
from fastapi.testclient import TestClient
from PIL import Image
from pydantic import SecretStr

from app.config import Settings
# Importing the app during collection must not load the developer's local file.
with patch.dict(Settings.model_config, {"env_file": None}):
    from app.main import create_app
from app.schemas import Classification, ExtractedTransaction, ScanResult

@pytest.fixture(autouse=True)
def forbid_live_http(monkeypatch):
    def refused(*args, **kwargs):
        raise AssertionError("Use an explicit mock HTTP transport in tests")

    monkeypatch.setattr(httpx.HTTPTransport, "handle_request", refused)
    monkeypatch.setattr(httpx.AsyncHTTPTransport, "handle_async_request", refused)


TEST_TOKEN = "synthetic-test-token"
SCAN_URL = "/internal/v1/transactions/scan"


def image_bytes(image_format: str = "PNG", size: tuple[int, int] = (4, 4)) -> bytes:
    with BytesIO() as buffer, Image.new("RGB", size, color="white") as image:
        image.save(buffer, format=image_format)
        return buffer.getvalue()


def multipart(image: bytes, context: dict | str | bytes) -> list:
    if isinstance(context, dict):
        context = json.dumps(context, ensure_ascii=False)
    return [
        ("image", ("synthetic.jpg", image, "image/jpeg")),
        ("context", (None, context)),
    ]


@pytest.fixture
def settings() -> Settings:
    return Settings(
        _env_file=None,
        app_env="local",
        ai_service_token=SecretStr(TEST_TOKEN),
        ocr_space_api_key=SecretStr(""),
        gemini_api_key=SecretStr(""),
        ai_max_image_bytes=1_000_000,
        ai_max_image_pixels=12_000_000,
        ai_request_timeout=75,
        ai_provider_calls_enabled=False,
        log_level="INFO",
    )


@pytest.fixture
def pipeline() -> AsyncMock:
    return AsyncMock(return_value=ScanResult(
        extracted=ExtractedTransaction(),
        classification=Classification(transaction_type="UNKNOWN"),
    ))


@pytest.fixture
def client(settings: Settings, pipeline: AsyncMock):
    with TestClient(create_app(settings, pipeline)) as test_client:
        yield test_client


@pytest.fixture
def authorization() -> dict[str, str]:
    return {"Authorization": f"Bearer {TEST_TOKEN}"}


@pytest.fixture
def context() -> dict:
    return {"locale": "vi-VN", "timezone": "Asia/Ho_Chi_Minh", "categories": []}
