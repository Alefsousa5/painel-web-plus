import os
from datetime import timedelta


def env_bool(name: str, default: bool = False) -> bool:
    value = os.getenv(name)
    if value is None:
        return default
    return value.strip().lower() in {"1", "true", "yes", "on"}


class Config:
    APP_ENV = os.getenv("APP_ENV", "development")
    SECRET_KEY = os.getenv("SECRET_KEY", "dev-only-change-me")
    SQLALCHEMY_DATABASE_URI = os.getenv(
        "DATABASE_URL", "sqlite:///userpanel-dev.sqlite3"
    ).replace("postgres://", "postgresql://", 1)
    SQLALCHEMY_TRACK_MODIFICATIONS = False
    SQLALCHEMY_ENGINE_OPTIONS = {
        "pool_pre_ping": True,
        "pool_recycle": 300,
    }

    SESSION_COOKIE_HTTPONLY = True
    SESSION_COOKIE_SECURE = env_bool("SESSION_COOKIE_SECURE", APP_ENV == "production")
    SESSION_COOKIE_SAMESITE = "Lax"
    PERMANENT_SESSION_LIFETIME = timedelta(hours=8)
    WTF_CSRF_TIME_LIMIT = 3600
    MAX_CONTENT_LENGTH = 64 * 1024

    SYSTEM_HELPER_MODE = os.getenv("SYSTEM_HELPER_MODE", "mock")
    SYSTEM_HELPER_PATH = os.getenv(
        "SYSTEM_HELPER_PATH", "/usr/local/sbin/usermgr-system-helper"
    )
    MOCK_LINUX_STORE = os.getenv(
        "MOCK_LINUX_STORE", "/tmp/userpanel-mock-users.json"
    )

    PASSWORD_MIN_LENGTH = 12
    LOGIN_MAX_FAILURES = 5
    LOGIN_WINDOW_MINUTES = 15

    @classmethod
    def validate(cls) -> None:
        if cls.APP_ENV != "production":
            return
        if cls.SECRET_KEY in {"dev-only-change-me", "change-me"} or len(cls.SECRET_KEY) < 32:
            raise RuntimeError("SECRET_KEY insegura ou ausente no ambiente de produção.")
        if not cls.SQLALCHEMY_DATABASE_URI.startswith("postgresql"):
            raise RuntimeError("Produção exige PostgreSQL em DATABASE_URL.")
        if cls.SYSTEM_HELPER_MODE != "sudo":
            raise RuntimeError("Produção exige SYSTEM_HELPER_MODE=sudo.")
