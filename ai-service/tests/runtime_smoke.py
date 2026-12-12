"""Run the actual ASGI app at 127.0.0.1:8001 with both HTTP providers mocked."""
import asyncio
import json
import socket

import httpx
import uvicorn

# conftest imports the entrypoint with dotenv disabled and provides synthetic inputs.
from .conftest import SCAN_URL, TEST_TOKEN, create_app, image_bytes, multipart
from .synthetic import BIDV_TEXT, CATEGORIES, draft, gemini_body, ocr_body
from app.config import Settings
from app.schemas import ScanResponse


async def run(listener: socket.socket) -> None:
    calls = []
    def ocr(request: httpx.Request):
        assert request.url.host == "api.ocr.space"
        calls.append("ocr")
        return httpx.Response(200, json=ocr_body(BIDV_TEXT))

    def gemini(request: httpx.Request):
        assert request.url.host == "generativelanguage.googleapis.com"
        calls.append("gemini")
        return httpx.Response(200, json=gemini_body(draft()))

    settings = Settings(
        _env_file=None, app_env="local", ai_service_token=TEST_TOKEN, ai_provider_calls_enabled=True,
        ocr_space_api_key="synthetic-ocr-key", gemini_api_key="synthetic-gemini-key",
    )
    app = create_app(settings, ocr_transport=httpx.MockTransport(ocr), gemini_transport=httpx.MockTransport(gemini))
    config = uvicorn.Config(app, host="127.0.0.1", port=8001, access_log=False, log_level="info")
    server = uvicorn.Server(config)
    task = asyncio.create_task(server.serve(sockets=[listener]))
    try:
        for _ in range(100):
            if server.started:
                break
            if task.done():
                task.result()
            await asyncio.sleep(0.05)
        assert server.started, "Local smoke server did not start"
        async with httpx.AsyncClient(base_url="http://127.0.0.1:8001", trust_env=False, timeout=10) as client:
            health = await client.get("/health")
            assert health.status_code == 200 and health.json() == {"status": "ok", "service": "finmate-ai"}
            schema = (await client.get("/openapi.json")).json()
            operation = schema["paths"][SCAN_URL]["post"]
            assert "multipart/form-data" in operation["requestBody"]["content"]
            assert schema["components"]["schemas"]["ScanResponse"]["properties"]["requires_confirmation"]["const"] is True

            rejected = await client.post(SCAN_URL, content=b"intentionally invalid")
            assert rejected.status_code == 401 and rejected.json()["code"] == "UNAUTHENTICATED"
            assert calls == []
            scanned = await client.post(SCAN_URL, headers={
                "Authorization": f"Bearer {TEST_TOKEN}", "X-Request-ID": "cp2-loopback",
            }, files=multipart(image_bytes(), {
                "locale": "vi-VN", "timezone": "Asia/Ho_Chi_Minh", "categories": CATEGORIES,
            }))
            assert scanned.status_code == 200, scanned.json()
            payload = ScanResponse.model_validate_json(scanned.content)
            assert calls == ["ocr", "gemini"]
            assert payload.extracted.amount == "174540.50"
            print("PASS health=200 openapi=200 auth=401 mocked_scan=200 provider_mocks=ocr:1,gemini:1")
            print(json.dumps(payload.model_dump(mode="json"), ensure_ascii=True))
    finally:
        server.should_exit = True
        await asyncio.wait_for(task, 5)
        print("PASS checkpoint server stopped")


def main() -> None:
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as listener:
        if hasattr(socket, "SO_EXCLUSIVEADDRUSE"):
            listener.setsockopt(socket.SOL_SOCKET, socket.SO_EXCLUSIVEADDRUSE, 1)
        try:
            listener.bind(("127.0.0.1", 8001))
        except OSError as exc:
            raise SystemExit(f"Cannot bind 127.0.0.1:8001 (OS error {exc.errno}); no existing service was stopped.") from None
        listener.listen()
        listener.setblocking(False)
        asyncio.run(run(listener))


if __name__ == "__main__":
    main()
