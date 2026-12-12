import logging
from contextlib import asynccontextmanager

import httpx

from fastapi import FastAPI
from fastapi.exceptions import RequestValidationError
from starlette.exceptions import HTTPException
from starlette.requests import Request
from starlette.responses import JSONResponse

from .config import Settings
from .errors import ApiError, error_response, validation_error
from .logging import RequestLoggingMiddleware, configure_dependency_logging
from .pipeline import ScanPipeline, provider_pipeline, unavailable_pipeline
from .routes import router


def create_app(
    settings: Settings | None = None, pipeline: ScanPipeline | None = None, *,
    ocr_transport: httpx.AsyncBaseTransport | None = None,
    gemini_transport: httpx.AsyncBaseTransport | None = None,
) -> FastAPI:
    if (ocr_transport is None) != (gemini_transport is None):
        raise ValueError("Supply both provider transports for an isolated scan.")
    config = settings if settings is not None else Settings()
    configure_dependency_logging()
    @asynccontextmanager
    async def lifespan(application: FastAPI):
        if pipeline is not None:
            yield
            return
        async with provider_pipeline(config, ocr_transport=ocr_transport, gemini_transport=gemini_transport) as scan:
            application.state.pipeline = scan
            try:
                yield
            finally:
                application.state.pipeline = unavailable_pipeline

    application = FastAPI(
        title="FinMate AI Service",
        description="Internal transaction image extraction and classification. Results are drafts for review.",
        lifespan=lifespan,
        version="0.1.0",
        debug=False,
        telemetry={"auto_configure": False, "tracing": False, "metrics": False, "logs": False},
        docs_url=None if config.app_env.lower() == "production" else "/docs",
        redoc_url=None if config.app_env.lower() == "production" else "/redoc",
        openapi_url=None if config.app_env.lower() == "production" else "/openapi.json",
    )
    application.state.settings = config
    application.state.pipeline = pipeline if pipeline is not None else unavailable_pipeline
    application.add_middleware(RequestLoggingMiddleware, log_level=config.log_level)
    application.include_router(router)

    @application.exception_handler(RequestValidationError)
    async def invalid_request(request: Request, _: RequestValidationError) -> JSONResponse:
        return await error_response(request, validation_error("body", "Invalid request."))

    @application.exception_handler(HTTPException)
    async def http_error(request: Request, exc: HTTPException) -> JSONResponse:
        messages = {
            404: ("NOT_FOUND", "Resource not found."),
            405: ("METHOD_NOT_ALLOWED", "Method not allowed."),
        }
        code, message = messages.get(exc.status_code, ("HTTP_ERROR", "Request could not be processed."))
        return await error_response(request, ApiError(exc.status_code, code, message, headers=exc.headers))

    return application


app = create_app()


if __name__ == "__main__":
    import uvicorn

    settings = app.state.settings
    logging.basicConfig(level=settings.log_level)
    uvicorn.run(app, host=settings.host, port=settings.port, log_level=settings.log_level.lower(), access_log=False)
