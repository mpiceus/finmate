import asyncio
from contextvars import ContextVar
from dataclasses import dataclass
from enum import Enum
from time import monotonic
from typing import Awaitable, Callable, TypeVar

import httpx


class Failure(str, Enum):
    CONFIG = "CONFIG"
    RATE_LIMIT = "RATE_LIMIT"
    CONNECTION = "CONNECTION"
    TIMEOUT = "TIMEOUT"
    SERVER = "SERVER"
    INVALID_RESPONSE = "INVALID_RESPONSE"
    INVALID_JSON = "INVALID_JSON"
    SCHEMA = "SCHEMA"
    UNREADABLE = "UNREADABLE"
    SAFETY = "SAFETY"


class ProviderError(Exception):
    def __init__(self, kind: Failure):
        super().__init__(kind.value)
        self.kind = kind


request_deadline: ContextVar[float | None] = ContextVar("scan_deadline", default=None)
request_id: ContextVar[str] = ContextVar("scan_request_id", default="-")
TEMPORARY = frozenset({Failure.CONNECTION, Failure.TIMEOUT, Failure.SERVER})
T = TypeVar("T")


@dataclass
class Budget:
    deadline: float
    retries: int = 0

    async def run(self, call: Callable[[float], Awaitable[T]]) -> T:
        backoff = 0.15
        for attempt in range(2):
            remaining = self.deadline - monotonic()
            if remaining <= 0:
                raise ProviderError(Failure.TIMEOUT)
            try:
                return await asyncio.wait_for(call(remaining), remaining)
            except asyncio.TimeoutError:
                raise ProviderError(Failure.TIMEOUT) from None
            except ProviderError as exc:
                if attempt or exc.kind not in TEMPORARY or self.deadline - monotonic() < backoff + 0.05:
                    raise
                await asyncio.sleep(backoff)
                if self.deadline <= monotonic():
                    raise ProviderError(Failure.TIMEOUT) from None
                self.retries += 1
        raise AssertionError("retry loop must return or raise")


def http_failure(status: int) -> ProviderError:
    if status in (401, 403):
        return ProviderError(Failure.CONFIG)
    if status == 429:
        return ProviderError(Failure.RATE_LIMIT)
    if status in (408, 504):
        return ProviderError(Failure.TIMEOUT)
    if 500 <= status <= 599:
        return ProviderError(Failure.SERVER)
    return ProviderError(Failure.INVALID_RESPONSE)


class LimitedStream(httpx.AsyncByteStream):
    def __init__(self, inner: httpx.AsyncByteStream, limit: int):
        self.inner = inner
        self.limit = limit

    async def __aiter__(self):
        total = 0
        async for chunk in self.inner:
            total += len(chunk)
            if total > self.limit:
                raise ProviderError(Failure.INVALID_RESPONSE)
            yield chunk

    async def aclose(self):
        await self.inner.aclose()


class BoundedTransport(httpx.AsyncBaseTransport):
    """Bound response bytes before SDK buffering or JSON decoding."""

    def __init__(self, inner: httpx.AsyncBaseTransport, limit: int):
        self.inner = inner
        self.limit = limit

    async def handle_async_request(self, request: httpx.Request) -> httpx.Response:
        request.headers["accept-encoding"] = "identity"
        response = await self.inner.handle_async_request(request)
        if response.status_code >= 300:
            await response.aclose()
            raise http_failure(response.status_code)
        length = response.headers.get("content-length")
        if (response.headers.get("content-encoding", "identity").lower() != "identity"
            or (length is not None and (not length.isdecimal() or len(length) > 10 or int(length) > self.limit))):
            await response.aclose()
            raise ProviderError(Failure.INVALID_RESPONSE)
        response.stream = LimitedStream(response.stream, self.limit)
        return response

    async def aclose(self):
        await self.inner.aclose()


def provider_http_client(limit: int, transport: httpx.AsyncBaseTransport | None = None) -> httpx.AsyncClient:
    return httpx.AsyncClient(
        transport=BoundedTransport(transport if transport is not None else httpx.AsyncHTTPTransport(retries=0, trust_env=False), limit),
        trust_env=False,
        follow_redirects=False,
    )
