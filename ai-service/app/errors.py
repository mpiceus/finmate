from fastapi import Request
from fastapi.responses import JSONResponse
from pydantic import BaseModel


class ErrorResponse(BaseModel):
    code: str
    message: str
    request_id: str
    errors: dict[str, list[str]] | None = None


class ApiError(Exception):
    def __init__(
        self,
        status: int,
        code: str,
        message: str,
        errors: dict[str, list[str]] | None = None,
        headers: dict[str, str] | None = None,
    ) -> None:
        super().__init__(message)
        self.status = status
        self.code = code
        self.message = message
        self.errors = errors
        self.headers = headers


def validation_error(field: str, message: str) -> ApiError:
    return ApiError(422, "VALIDATION_ERROR", "Invalid scan request.", {field: [message]})


async def error_response(request: Request, error: ApiError) -> JSONResponse:
    request.state.error_code = error.code
    response = ErrorResponse(
        code=error.code,
        message=error.message,
        request_id=request.state.request_id,
        errors=error.errors,
    )
    return JSONResponse(
        response.model_dump(exclude_none=True),
        status_code=error.status,
        headers=error.headers,
    )
