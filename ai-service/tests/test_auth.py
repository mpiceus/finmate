import asyncio

import pytest
from fastapi.testclient import TestClient
from pydantic import SecretStr

from app.main import create_app

from .conftest import SCAN_URL, image_bytes, multipart


@pytest.mark.parametrize("token", [None, "wrong-test-token", "unconfigured-token"])
def test_unauthorized_scan_does_not_read_the_asgi_receive_channel(settings, pipeline, token):
    if token == "unconfigured-token":
        settings.ai_service_token = SecretStr("")
    app = create_app(settings, pipeline)
    headers = [(b"content-type", b"multipart/form-data; boundary=invalid")]
    if token is not None:
        headers.append((b"authorization", f"Bearer {token}".encode()))
    scope = {
        "type": "http",
        "asgi": {"version": "3.0", "spec_version": "2.4"},
        "http_version": "1.1",
        "method": "POST",
        "scheme": "http",
        "path": SCAN_URL,
        "raw_path": SCAN_URL.encode(),
        "root_path": "",
        "query_string": b"",
        "headers": headers,
    }
    messages = []
    reads = 0

    async def receive():
        nonlocal reads
        reads += 1
        raise AssertionError("Unauthorized request read the body")

    async def send(message):
        messages.append(message)

    asyncio.run(app(scope, receive, send))

    assert reads == 0
    assert messages[0]["status"] == 401
    assert (b"www-authenticate", b"Bearer") in messages[0]["headers"]
    assert b"UNAUTHENTICATED" in messages[1]["body"]
    pipeline.assert_not_awaited()


def test_valid_token_allows_pipeline(client, pipeline, authorization, context):
    response = client.post(SCAN_URL, headers=authorization, files=multipart(image_bytes(), context))
    assert response.status_code == 200
    pipeline.assert_awaited_once()


def test_valid_token_does_not_make_invalid_request_reach_pipeline(client, pipeline, authorization):
    response = client.post(SCAN_URL, headers=authorization, json={})
    assert response.status_code == 415
    pipeline.assert_not_awaited()
