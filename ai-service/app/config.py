from pathlib import Path
from typing import Literal

from pydantic import Field, SecretStr
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=Path(__file__).resolve().parents[1] / ".env",
        env_file_encoding="utf-8",
        hide_input_in_errors=True,
        allow_inf_nan=False,
    )

    app_env: str = "local"
    host: str = "127.0.0.1"
    port: int = Field(default=8001, ge=1, le=65535)
    log_level: Literal["DEBUG", "INFO", "WARNING", "ERROR", "CRITICAL"] = "INFO"
    ai_service_token: SecretStr = Field(default=SecretStr(""), repr=False)

    ai_provider_calls_enabled: bool = False
    ocr_space_api_key: SecretStr = Field(default=SecretStr(""), repr=False)
    ocr_space_engine: int = Field(default=2, ge=1, le=3)
    ocr_space_timeout: float = Field(default=30, gt=0)

    gemini_api_key: SecretStr = Field(default=SecretStr(""), repr=False)
    gemini_model: str = "gemini-3.1-flash-lite"
    gemini_timeout: float = Field(default=30, gt=0)

    ai_max_image_bytes: int = Field(default=1_000_000, ge=1, le=1_000_000)
    ai_max_image_pixels: int = Field(default=12_000_000, ge=1, le=12_000_000)
    ai_request_timeout: float = Field(default=75, gt=0)
