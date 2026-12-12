from secrets import compare_digest
from typing import Annotated

from fastapi import Request, Security
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

from .errors import ApiError

bearer = HTTPBearer(auto_error=False, scheme_name="InternalBearer")


async def require_internal_token(
    request: Request,
    credentials: Annotated[HTTPAuthorizationCredentials | None, Security(bearer)],
) -> None:
    expected = request.app.state.settings.ai_service_token.get_secret_value()
    if (
        not expected.strip()
        or credentials is None
        or not compare_digest(credentials.credentials.encode("utf-8"), expected.encode("utf-8"))
    ):
        raise ApiError(
            401,
            "UNAUTHENTICATED",
            "A valid internal bearer token is required.",
            headers={"WWW-Authenticate": "Bearer"},
        )
