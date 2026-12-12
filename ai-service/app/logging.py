import logging
import re
from time import perf_counter
from uuid import uuid4
from warnings import filterwarnings

from PIL import Image
from starlette.datastructures import Headers, MutableHeaders
from starlette.requests import Request
from starlette.types import ASGIApp, Message, Receive, Scope, Send

from .errors import ApiError, error_response
from .routes import SCAN_PATH

REQUEST_ID_PATTERN = re.compile(r"[A-Za-z0-9][A-Za-z0-9._-]{0,63}")
logger = logging.getLogger("finmate_ai.requests")


def configure_dependency_logging() -> None:
    # Pillow debug messages can contain embedded profile names.
    for name in ("PIL.PngImagePlugin", "PIL.JpegImagePlugin", "python_multipart.multipart"):
        logging.getLogger(name).disabled = True
    # HTTP and SDK debug logs may contain request URLs, bodies or token metadata.
    for name in ("google_genai", "google.genai", "google.auth", "httpx", "httpcore", "tenacity", "aiohttp"):
        logging.getLogger(name).setLevel(logging.CRITICAL + 1)
        for child in tuple(logging.Logger.manager.loggerDict):
            if child.startswith(f"{name}."):
                logging.getLogger(child).setLevel(logging.CRITICAL + 1)
    filterwarnings("error", category=Image.DecompressionBombWarning)


class RequestLoggingMiddleware:
    def __init__(self, app: ASGIApp, log_level: str) -> None:
        self.app = app
        self.log_level = logging.getLevelName(log_level)

    async def __call__(self, scope: Scope, receive: Receive, send: Send) -> None:
        if scope["type"] != "http":
            await self.app(scope, receive, send)
            return

        started = perf_counter()
        state = scope.setdefault("state", {})
        incoming = Headers(scope=scope).get("x-request-id", "")
        request_id = incoming if REQUEST_ID_PATTERN.fullmatch(incoming) else uuid4().hex
        state["request_id"] = request_id
        path = scope["path"]
        endpoint = path if path in {"/health", SCAN_PATH, "/openapi.json", "/docs", "/redoc"} else "other"
        status = None

        async def send_with_request_id(message: Message) -> None:
            nonlocal status
            if message["type"] == "http.response.start":
                status = message["status"]
                MutableHeaders(scope=message)["x-request-id"] = request_id
            await send(message)

        try:
            await self.app(scope, receive, send_with_request_id)
        except Exception as exception:
            if status is not None:
                raise
            error = exception if isinstance(exception, ApiError) else ApiError(
                500, "INTERNAL_ERROR", "Internal service error."
            )
            response = await error_response(Request(scope), error)
            await response(scope, receive, send_with_request_id)
        finally:
            level = logging.ERROR if status == 500 else logging.INFO
            if level >= self.log_level and status is not None:
                logger.log(
                    level,
                    "request_id=%s endpoint=%s status=%d duration_ms=%.1f image_size=%s error_code=%s",
                    request_id,
                    endpoint,
                    status,
                    (perf_counter() - started) * 1000,
                    state.get("image_size", "-"),
                    state.get("error_code", "-"),
                )
