import re

import pytest
from fastapi.testclient import TestClient
from pydantic import ValidationError

from app.main import create_app
from app.schemas import Classification, ExtractedTransaction, ScanResponse, ScanResult

from .conftest import SCAN_URL, image_bytes, multipart


def test_internal_response_has_exact_fields_and_nullable_values(client, authorization, context):
    request_id = "synthetic.request-123"
    response = client.post(
        SCAN_URL, headers={**authorization, "X-Request-ID": request_id},
        files=multipart(image_bytes(), context),
    )
    assert response.status_code == 200
    assert response.headers["x-request-id"] == request_id
    assert response.json() == {
        "request_id": request_id,
        "extracted": {
            "amount": None, "currency": None, "transaction_date": None,
            "observed_date": None, "note": None,
        },
        "classification": {
            "transaction_type": "UNKNOWN", "category_key": None, "reason_code": None,
        },
        "missing_fields": [],
        "warnings": [],
        "requires_confirmation": True,
    }


def test_decimal_string_utc_and_category_token_round_trip(client, pipeline, authorization, context):
    key = "synthetic.category-1"
    context["categories"] = [
        {"key": key, "label": "Danh mục mẫu", "type": "EXPENSE", "parent_path": ["Nhóm mẫu"]},
    ]
    pipeline.return_value = ScanResult(
        extracted=ExtractedTransaction(amount="12.30", currency="VND", transaction_date="2026-01-01T03:00:00+00:00"),
        classification=Classification(transaction_type="EXPENSE", category_key=key),
    )
    response = client.post(SCAN_URL, headers=authorization, files=multipart(image_bytes(), context))
    assert response.status_code == 200
    assert response.json()["extracted"]["amount"] == "12.30"
    assert response.json()["extracted"]["transaction_date"] == "2026-01-01T03:00:00Z"
    assert response.json()["classification"]["category_key"] == key
    assert pipeline.await_args.args[1].categories[0].parent_path == ["Nhóm mẫu"]


@pytest.mark.parametrize("value", [12.30, 12, "1e3", "0.00", "10000000000000.00", "12.345"])
def test_rejects_invalid_amounts(value):
    with pytest.raises(ValidationError):
        ExtractedTransaction(amount=value)


@pytest.mark.parametrize("value", ["2026-01-01T10:00:00+07:00", "2026-01-01T03:00:00", "2026-01-01", 1])
def test_rejects_transaction_timestamps_without_explicit_utc(value):
    with pytest.raises(ValidationError):
        ExtractedTransaction(transaction_date=value)


def test_observed_date_stays_separate_from_timestamp():
    result = ExtractedTransaction(observed_date="2026-01-01")
    assert result.transaction_date is None
    assert result.model_dump(mode="json")["observed_date"] == "2026-01-01"


@pytest.mark.parametrize("confirmation", [False, 1, "true"])
def test_requires_confirmation_is_always_boolean_true(confirmation):
    with pytest.raises(ValidationError):
        ScanResponse(
            request_id="test", extracted={}, classification={"transaction_type": "UNKNOWN"},
            requires_confirmation=confirmation,
        )


@pytest.mark.parametrize(
    ("field", "value"),
    [("raw_ocr", "synthetic"), ("source_account_number", "sample"), ("counterparty_account_number", "sample"),
     ("transaction_reference", "sample"), ("account_id", 1), ("category_id", 2)],
)
def test_pipeline_cannot_add_non_contract_fields(client, pipeline, authorization, context, field, value):
    pipeline.return_value = {
        "extracted": {field: value},
        "classification": {"transaction_type": "UNKNOWN"},
    }
    response = client.post(SCAN_URL, headers=authorization, files=multipart(image_bytes(), context))
    assert response.status_code == 500
    assert response.json()["code"] == "INTERNAL_ERROR"
    assert field not in response.text


def test_rejects_category_key_outside_context(client, pipeline, authorization, context):
    pipeline.return_value = {
        "extracted": {},
        "classification": {"transaction_type": "EXPENSE", "category_key": "out-of-context"},
    }
    response = client.post(SCAN_URL, headers=authorization, files=multipart(image_bytes(), context))
    assert response.status_code == 500
    assert "out-of-context" not in response.text


def test_default_pipeline_returns_unavailable_without_provider_configuration(settings, authorization, context):
    settings.ai_provider_calls_enabled = True
    with TestClient(create_app(settings)) as client:
        response = client.post(SCAN_URL, headers=authorization, files=multipart(image_bytes(), context))
    assert response.status_code == 503
    assert response.json()["code"] == "AI_UNAVAILABLE"
    assert set(response.json()) == {"code", "message", "request_id"}


@pytest.mark.parametrize("invalid_request_id", [None, "bad/request", "a" * 65])
def test_creates_new_request_id(client, authorization, context, invalid_request_id):
    headers = dict(authorization)
    if invalid_request_id is not None:
        headers["X-Request-ID"] = invalid_request_id
    response = client.post(SCAN_URL, headers=headers, files=multipart(image_bytes(), context))
    request_id = response.json()["request_id"]
    assert request_id != invalid_request_id
    assert re.fullmatch(r"[0-9a-f]{32}", request_id)
    assert response.headers["x-request-id"] == request_id


def test_openapi_exposes_multipart_contract_and_bearer_scheme(client):
    response = client.get("/openapi.json")
    assert response.status_code == 200
    schema = response.json()
    endpoint = schema["paths"][SCAN_URL]["post"]
    body = endpoint["requestBody"]["content"]["multipart/form-data"]["schema"]
    assert set(body["required"]) == {"image", "context"}
    assert body["properties"]["image"]["format"] == "binary"
    assert body["properties"]["context"]["contentSchema"]["properties"]["categories"]["items"]["properties"]["type"]["enum"] == [
        "INCOME", "EXPENSE",
    ]
    assert endpoint["security"] == [{"InternalBearer": []}]
    assert schema["components"]["securitySchemes"]["InternalBearer"]["scheme"] == "bearer"
    assert set(endpoint["responses"]) == {"200", "401", "413", "415", "422", "500", "503"}
