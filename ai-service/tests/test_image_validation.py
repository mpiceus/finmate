from io import BytesIO
from tempfile import SpooledTemporaryFile

import pytest
from fastapi.testclient import TestClient
from PIL import Image
from starlette import formparsers

from app.main import create_app
from app.routes import MULTIPART_OVERHEAD_BYTES
from app.schemas import MAX_CATEGORIES, MAX_CONTEXT_BYTES

from .conftest import SCAN_URL, image_bytes, multipart


@pytest.mark.parametrize("image_format", ["JPEG", "PNG"])
def test_decodes_real_image_instead_of_trusting_filename_or_mime(
    client, pipeline, authorization, context, image_format
):
    parts = multipart(image_bytes(image_format), context)
    parts[0] = ("image", ("../not-an-image.txt", parts[0][1][1], "text/plain"))
    response = client.post(SCAN_URL, headers=authorization, files=parts)
    assert response.status_code == 200
    assert pipeline.await_args.args[0].media_type == f"image/{image_format.lower()}"


@pytest.mark.parametrize(
    ("data", "status", "code"),
    [
        (b"", 422, "IMAGE_UNREADABLE"),
        (b"pretend image", 415, "UNSUPPORTED_IMAGE_TYPE"),
        (b"\x89PNG\r\n\x1a\ninvalid", 422, "IMAGE_UNREADABLE"),
        (b"\xff\xd8\xffinvalid", 422, "IMAGE_UNREADABLE"),
        (b"x" * 1_000_001, 413, "IMAGE_TOO_LARGE"),
    ],
)
def test_bad_image_is_rejected(client, pipeline, authorization, context, data, status, code):
    response = client.post(SCAN_URL, headers=authorization, files=multipart(data, context))
    assert response.status_code == status
    assert response.json()["code"] == code
    pipeline.assert_not_awaited()


def test_truncated_jpeg_is_rejected(client, pipeline, authorization, context):
    response = client.post(
        SCAN_URL, headers=authorization, files=multipart(image_bytes("JPEG")[:-2], context)
    )
    assert response.status_code == 422
    assert response.json()["code"] == "IMAGE_UNREADABLE"
    pipeline.assert_not_awaited()


def test_animated_png_is_rejected(client, pipeline, authorization, context):
    with BytesIO() as buffer, Image.new("RGB", (4, 4)) as first, Image.new("RGB", (4, 4), "white") as second:
        first.save(buffer, format="PNG", save_all=True, append_images=[second])
        payload = buffer.getvalue()
    response = client.post(SCAN_URL, headers=authorization, files=multipart(payload, context))
    assert response.status_code == 415
    pipeline.assert_not_awaited()


def test_rejects_pixels_above_configured_limit(settings, pipeline, authorization, context):
    settings.ai_max_image_pixels = 15
    with TestClient(create_app(settings, pipeline)) as client:
        response = client.post(SCAN_URL, headers=authorization, files=multipart(image_bytes(), context))
    assert response.status_code == 413
    assert response.json()["code"] == "IMAGE_TOO_LARGE"
    pipeline.assert_not_awaited()


def test_handles_pillow_decompression_bomb(client, pipeline, authorization, context, monkeypatch):
    payload = image_bytes()
    monkeypatch.setattr(Image, "MAX_IMAGE_PIXELS", 4)
    response = client.post(SCAN_URL, headers=authorization, files=multipart(payload, context))
    assert response.status_code == 413
    assert response.json()["code"] == "IMAGE_TOO_LARGE"
    pipeline.assert_not_awaited()


@pytest.mark.parametrize("field", ["image", "context", "other"])
def test_rejects_extra_and_duplicate_multipart_parts(
    client, pipeline, authorization, context, field
):
    parts = multipart(image_bytes(), context)
    extra = parts[0][1] if field == "image" else (None, "{}")
    response = client.post(SCAN_URL, headers=authorization, files=[*parts, (field, extra)])
    assert response.status_code == 422
    pipeline.assert_not_awaited()


@pytest.mark.parametrize(
    "invalid",
    [
        "not-json",
        " " * (MAX_CONTEXT_BYTES + 1),
        b'{"locale":"vi-VN","timezone":"UTC","categories":[],"\xff":0}',
        {"user_id": 1},
        {"timezone": "Invalid/Timezone"},
        {"categories": [{"key": "one", "label": "First", "type": "TRANSFER"}]},
        {"categories": [{"key": "one", "label": "First", "type": "EXPENSE"}] * 2},
        {"categories": [{"key": str(i), "label": "Item", "type": "INCOME"} for i in range(MAX_CATEGORIES + 1)]},
        {"categories": [{"key": "one", "label": "a" * 121, "type": "INCOME"}]},
    ],
)
def test_rejects_invalid_context(client, pipeline, authorization, context, invalid):
    payload = context | invalid if isinstance(invalid, dict) else invalid
    response = client.post(SCAN_URL, headers=authorization, files=multipart(image_bytes(), payload))
    assert response.status_code == 422
    assert response.json()["code"] == "VALIDATION_ERROR"
    assert "errors" in response.json()
    pipeline.assert_not_awaited()


@pytest.mark.parametrize("with_content_length", [True, False])
def test_enforces_total_body_limit(client, pipeline, authorization, with_content_length):
    maximum = 1_000_000 + MAX_CONTEXT_BYTES + MULTIPART_OVERHEAD_BYTES
    oversized = b"x" * maximum
    body = b"--test\r\nContent-Disposition: form-data; name=\"image\"; filename=\"a.png\"\r\n\r\n"
    headers = {**authorization, "Content-Type": "multipart/form-data; boundary=test"}
    if with_content_length:
        headers["Content-Length"] = str(maximum + 1)
        content = b""
    else:
        content = iter((body, oversized))
    response = client.post(SCAN_URL, headers=headers, content=content)
    assert response.status_code == 413
    assert response.json()["code"] == "REQUEST_TOO_LARGE"
    pipeline.assert_not_awaited()


@pytest.mark.parametrize("complete", [True, False])
def test_closes_upload_files_on_success_and_parse_error(
    client, pipeline, authorization, context, monkeypatch, complete
):
    opened = []

    def tracked_file(*args, **kwargs):
        file = SpooledTemporaryFile(*args, **kwargs)
        opened.append(file)
        return file

    monkeypatch.setattr(formparsers, "SpooledTemporaryFile", tracked_file)
    if complete:
        response = client.post(SCAN_URL, headers=authorization, files=multipart(image_bytes(), context))
        assert response.status_code == 200
    else:
        response = client.post(
            SCAN_URL,
            headers={**authorization, "Content-Type": "multipart/form-data; boundary=test"},
            content=b"--test\r\nContent-Disposition: form-data; name=\"image\"; filename=\"a.png\"\r\n\r\nincomplete",
        )
        assert response.status_code == 422
        pipeline.assert_not_awaited()
    assert len(opened) == 1 and opened[0].closed
