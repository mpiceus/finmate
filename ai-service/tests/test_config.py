import asyncio
import logging
from pathlib import Path

import pytest
from fastapi.testclient import TestClient
from pydantic import ValidationError

from app.config import Settings
from app.main import create_app

from .conftest import SCAN_URL, TEST_TOKEN, image_bytes, multipart


def test_dotenv_example_loads_without_provider_keys(monkeypatch):
    for field in Settings.model_fields:
        monkeypatch.delenv(field.upper(), raising=False)
    sample = Path(__file__).resolve().parents[1] / ".env.example"
    settings = Settings(_env_file=sample)
    assert (settings.host, settings.port, settings.ocr_space_engine) == ("127.0.0.1", 8001, 2)
    assert (settings.ocr_space_timeout, settings.gemini_timeout, settings.ai_request_timeout) == (30, 30, 75)
    assert not any(
        setting.get_secret_value()
        for setting in (settings.ai_service_token, settings.ocr_space_api_key, settings.gemini_api_key)
    )
    with TestClient(create_app(settings)) as client:
        assert client.get("/health").status_code == 200


def test_timeouts_and_host_can_be_set_via_environment(monkeypatch):
    monkeypatch.setenv("OCR_SPACE_TIMEOUT", "41.5")
    monkeypatch.setenv("GEMINI_TIMEOUT", "42")
    monkeypatch.setenv("AI_REQUEST_TIMEOUT", "100")
    monkeypatch.setenv("PORT", "8010")
    monkeypatch.setenv("HOST", "127.0.0.2")
    settings = Settings(_env_file=None)
    assert (settings.ocr_space_timeout, settings.gemini_timeout, settings.ai_request_timeout) == (41.5, 42, 100)
    assert (settings.host, settings.port) == ("127.0.0.2", 8010)


@pytest.mark.parametrize("value", ["0", "-1", "nan", "inf"])
def test_rejects_invalid_timeouts(monkeypatch, value):
    monkeypatch.setenv("AI_REQUEST_TIMEOUT", value)
    with pytest.raises(ValidationError):
        Settings(_env_file=None)


def test_settings_repr_masks_secrets(monkeypatch):
    marker = "synthetic-secret-for-settings-test"
    for name in ("AI_SERVICE_TOKEN", "OCR_SPACE_API_KEY", "GEMINI_API_KEY"):
        monkeypatch.setenv(name, marker)
    settings = Settings(_env_file=None)
    assert marker not in repr(settings)
    assert marker not in settings.model_dump_json()


def test_unexpected_error_never_logs_or_returns_secret(
    client, pipeline, authorization, context, caplog
):
    marker = "synthetic-secret-from-exception"
    pipeline.side_effect = RuntimeError(f"{marker} {TEST_TOKEN}")
    with caplog.at_level(logging.INFO, logger="finmate_ai.requests"):
        response = client.post(
            SCAN_URL, headers={**authorization, "X-Request-ID": "synthetic-500"},
            files=multipart(image_bytes(), context),
        )
    assert response.status_code == 500
    assert response.json() == {
        "code": "INTERNAL_ERROR", "message": "Internal service error.", "request_id": "synthetic-500",
    }
    assert marker not in response.text + caplog.text
    assert TEST_TOKEN not in response.text + caplog.text
    assert "Traceback" not in caplog.text
    assert "image_size=" in caplog.text
    assert "error_code=INTERNAL_ERROR" in caplog.text


def test_scan_deadline_maps_to_safe_error(settings, pipeline, authorization, context):
    async def slow_pipeline(*_):
        await asyncio.sleep(3)

    pipeline.side_effect = slow_pipeline
    settings.ai_request_timeout = 0.2
    with TestClient(create_app(settings, pipeline)) as client:
        response = client.post(SCAN_URL, headers=authorization, files=multipart(image_bytes(), context))
    assert response.status_code == 503
    assert response.json()["code"] == "AI_UNAVAILABLE"
