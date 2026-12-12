import re
from datetime import date, datetime, timedelta
from decimal import Decimal
from typing import Annotated, Literal
from zoneinfo import ZoneInfo, ZoneInfoNotFoundError

from pydantic import BaseModel, ConfigDict, Field, StrictStr, StringConstraints
from pydantic import field_validator

MAX_CONTEXT_BYTES = 32_768
MAX_CATEGORIES = 100

CategoryKey = Annotated[
    StrictStr, StringConstraints(pattern=r"^[A-Za-z0-9._~-]{1,64}$")
]
CategoryLabel = Annotated[
    StrictStr, StringConstraints(strip_whitespace=True, min_length=1, max_length=120)
]
AmountString = Annotated[
    StrictStr, StringConstraints(pattern=r"^(0|[1-9][0-9]{0,12})(\.[0-9]{1,2})?$")
]
ResultCode = Annotated[
    StrictStr, StringConstraints(pattern=r"^[A-Z][A-Z0-9_]{0,63}$")
]
UtcTimestamp = re.compile(
    r"[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}"
    r"(?:\.[0-9]{1,6})?(?:Z|\+00:00)"
)


class ContractModel(BaseModel):
    model_config = ConfigDict(
        extra="forbid", hide_input_in_errors=True, revalidate_instances="always"
    )


class CategoryContext(ContractModel):
    key: CategoryKey
    label: CategoryLabel
    type: Literal["INCOME", "EXPENSE"]
    parent_path: list[CategoryLabel] | None = Field(default=None, max_length=8)


class ScanContext(ContractModel):
    locale: StrictStr = Field(
        max_length=35, pattern=r"^[A-Za-z]{2,3}(-[A-Za-z0-9]{2,8})*$"
    )
    timezone: StrictStr = Field(min_length=1, max_length=64)
    categories: list[CategoryContext] = Field(max_length=MAX_CATEGORIES)

    @field_validator("timezone")
    @classmethod
    def iana_timezone(cls, value: str) -> str:
        try:
            ZoneInfo(value)
        except (ValueError, ZoneInfoNotFoundError):
            raise ValueError("timezone must be an IANA time zone") from None
        return value

    @field_validator("categories")
    @classmethod
    def unique_category_keys(cls, categories: list[CategoryContext]) -> list[CategoryContext]:
        if len({category.key for category in categories}) != len(categories):
            raise ValueError("category keys must be unique")
        return categories


class ExtractedTransaction(ContractModel):
    amount: AmountString | None = None
    currency: Annotated[StrictStr, Field(pattern=r"^[A-Z]{3}$")] | None = None
    transaction_date: datetime | None = None
    observed_date: date | None = None
    note: Annotated[StrictStr, Field(max_length=500)] | None = None

    @field_validator("amount")
    @classmethod
    def positive_amount(cls, value: str | None) -> str | None:
        if value is not None and Decimal(value) <= 0:
            raise ValueError("amount must be positive")
        return value

    @field_validator("transaction_date", mode="before")
    @classmethod
    def utc_input(cls, value: object) -> object:
        if value is None or isinstance(value, datetime):
            return value
        if not isinstance(value, str) or not UtcTimestamp.fullmatch(value):
            raise ValueError("transaction_date must be an ISO 8601 UTC timestamp")
        return value

    @field_validator("transaction_date")
    @classmethod
    def utc_offset(cls, value: datetime | None) -> datetime | None:
        if value is not None and value.utcoffset() != timedelta(0):
            raise ValueError("transaction_date must have UTC offset")
        return value

    @field_validator("observed_date", mode="before")
    @classmethod
    def date_only(cls, value: object) -> object:
        if value is None or type(value) is date:
            return value
        if not isinstance(value, str) or not re.fullmatch(r"[0-9]{4}-[0-9]{2}-[0-9]{2}", value):
            raise ValueError("observed_date must be a calendar date")
        return value


class Classification(ContractModel):
    transaction_type: Literal["INCOME", "EXPENSE", "TRANSFER", "UNKNOWN"]
    category_key: CategoryKey | None = None
    reason_code: ResultCode | None = None


class ScanResult(ContractModel):
    extracted: ExtractedTransaction
    classification: Classification
    missing_fields: list[
        Literal["amount", "currency", "transaction_date", "note", "transaction_type", "category_key"]
    ] = Field(default_factory=list, max_length=6)
    warnings: list[ResultCode] = Field(default_factory=list, max_length=20)


class ScanResponse(ScanResult):
    request_id: str
    requires_confirmation: Literal[True] = True

    @field_validator("requires_confirmation", mode="before")
    @classmethod
    def confirmation_is_required(cls, value: object) -> bool:
        if value is not True:
            raise ValueError("confirmation is required")
        return True


class HealthResponse(ContractModel):
    status: Literal["ok"] = "ok"
    service: Literal["finmate-ai"] = "finmate-ai"
