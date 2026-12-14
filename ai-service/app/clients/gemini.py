import json
from typing import Literal

import httpx
from google import genai
from google.genai import errors, types
from pydantic import BaseModel, ConfigDict, Field, StrictInt, StrictStr, ValidationError

from .common import Failure, ProviderError, http_failure
from ..prompts import EXTRACTION_INSTRUCTIONS, extraction_input
from ..schemas import ScanContext

GEMINI_RESPONSE_BYTES = 131_072
MAX_JSON_CHARS = 8_192
GEMINI_URL = "https://generativelanguage.googleapis.com"


class GeminiDraft(BaseModel):
    """Provider contract only. Approval and identifiers are not provider fields."""

    model_config = ConfigDict(extra="forbid", hide_input_in_errors=True)
    amount: StrictStr | None = Field(max_length=32)
    currency: StrictStr | None = Field(max_length=3)
    transaction_date: StrictStr | None = Field(max_length=40)
    observed_date: StrictStr | None = Field(max_length=10)
    note: StrictStr | None = Field(max_length=500)
    transaction_type: Literal["INCOME", "EXPENSE", "TRANSFER", "UNKNOWN"]
    category_key: StrictStr | None = Field(max_length=64)
    amount_line: StrictInt | None = Field(default=None, ge=1)
    date_line: StrictInt | None = Field(default=None, ge=1)
    note_line: StrictInt | None = Field(default=None, ge=1)
    classification_evidence_lines: list[StrictInt] = Field(default_factory=list, max_length=12)
    note_evidence_lines: list[StrictInt] = Field(default_factory=list, max_length=12)
    date_evidence: StrictStr | None = Field(default=None, max_length=160)
    time_evidence: StrictStr | None = Field(default=None, max_length=32)


class GeminiClient:
    def __init__(self, http: httpx.AsyncClient, api_key: str, model: str):
        self.model = model
        self._client = genai.Client(
            api_key=api_key, vertexai=False, enterprise=False,
            http_options=types.HttpOptions(
                base_url=GEMINI_URL, httpx_async_client=http,
                retry_options=types.HttpRetryOptions(attempts=1),
            ),
        )

    async def aclose(self) -> None:
        try:
            await self._client.aio.aclose()
        finally:
            self._client.close()

    async def extract(self, text: str, context: ScanContext, timeout: float) -> GeminiDraft:
        try:
            response = await self._client.aio.models.generate_content(
                model=self.model,
                contents=extraction_input(text, context),
                config=types.GenerateContentConfig(
                    http_options=types.HttpOptions(timeout=max(1, int(timeout * 1000))),
                    system_instruction=EXTRACTION_INSTRUCTIONS,
                    response_mime_type="application/json",
                    response_json_schema=GeminiDraft.model_json_schema(),
                    temperature=0,
                    candidate_count=1,
                    automatic_continuation=False,
                    max_output_tokens=1024,
                    automatic_function_calling=types.AutomaticFunctionCallingConfig(disable=True),
                ),
            )
        except errors.APIError as exc:
            raise http_failure(exc.code or 0) from None
        except httpx.TimeoutException:
            raise ProviderError(Failure.TIMEOUT) from None
        except httpx.TransportError:
            raise ProviderError(Failure.CONNECTION) from None
        except (json.JSONDecodeError, UnicodeError, RecursionError):
            raise ProviderError(Failure.INVALID_JSON) from None
        except (ValueError, TypeError, KeyError, AttributeError):
            # SDK validation or decoding of the upstream envelope.
            raise ProviderError(Failure.SCHEMA) from None

        feedback = response.prompt_feedback
        if feedback and feedback.block_reason and feedback.block_reason != "BLOCKED_REASON_UNSPECIFIED":
            raise ProviderError(Failure.SAFETY)
        candidates = response.candidates or []
        if len(candidates) != 1:
            raise ProviderError(Failure.INVALID_RESPONSE)
        candidate = candidates[0]
        if candidate.finish_reason in {"SAFETY", "RECITATION", "BLOCKLIST", "PROHIBITED_CONTENT", "SPII", "MODEL_ARMOR"}:
            raise ProviderError(Failure.SAFETY)
        if candidate.finish_reason != "STOP" or candidate.content is None:
            raise ProviderError(Failure.INVALID_RESPONSE)
        result = "".join(part.text for part in candidate.content.parts or [] if part.text and not part.thought)
        if not result or len(result) > MAX_JSON_CHARS:
            raise ProviderError(Failure.INVALID_RESPONSE)
        try:
            return GeminiDraft.model_validate_json(result)
        except ValidationError as exc:
            kind = Failure.INVALID_JSON if any(e["type"] == "json_invalid" for e in exc.errors(include_input=False)) else Failure.SCHEMA
            raise ProviderError(kind) from None
