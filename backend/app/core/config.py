from pathlib import Path
from typing import List

from pydantic_settings import BaseSettings, SettingsConfigDict


ROOT_ENV_FILE = Path(__file__).resolve().parents[3] / ".env"


class Settings(BaseSettings):
    """Centralized application settings loaded from environment variables."""

    APP_NAME: str = "Enterprise IT Helpdesk & SAP Support System"
    APP_ENV: str = "development"
    APP_VERSION: str = "0.3.0"
    DEBUG: bool = True
    API_V1_PREFIX: str = "/api/v1"

    BACKEND_HOST: str = "0.0.0.0"
    BACKEND_PORT: int = 8000

    # PostgreSQL configuration
    POSTGRES_SERVER: str = "localhost"
    POSTGRES_PORT: int = 5432
    POSTGRES_USER: str = "helpdesk_admin"
    POSTGRES_PASSWORD: str = "change_this_local_dev_password"
    POSTGRES_DB: str = "enterprise_helpdesk_db"
    DATABASE_URL: str = (
        "postgresql+psycopg://helpdesk_admin:change_this_local_dev_password"
        "@localhost:5432/enterprise_helpdesk_db"
    )
    SQLALCHEMY_ECHO: bool = False

    CORS_ORIGINS: List[str] = [
        "http://localhost:5173",
        "http://127.0.0.1:5173",
    ]

    model_config = SettingsConfigDict(
        env_file=str(ROOT_ENV_FILE),
        env_file_encoding="utf-8",
        case_sensitive=True,
        extra="ignore",
    )


settings = Settings()
