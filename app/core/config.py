from functools import lru_cache

from pydantic import Field, PostgresDsn
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
    )

    app_name: str = "service-api"
    app_env: str = Field(default="dev")
    log_level: str = Field(default="INFO")

    database_url: PostgresDsn

    git_sha: str = Field(default="unknown")
    image_tag: str = Field(default="unknown")


@lru_cache
def get_settings() -> Settings:
    return Settings()
