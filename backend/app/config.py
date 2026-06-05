from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    app_name: str = "AutoDiag API"
    database_url: str = "sqlite:///./autodiag.db"
    secret_key: str = "dev-secret-change-in-production"
    algorithm: str = "HS256"
    access_token_expire_minutes: int = 60 * 24 * 7
    cors_origins: str = "*"
    # Legacy FCM (deprecated, legacy endpoint disabled)
    fcm_server_key: str = ""

    # FCM HTTP v1 (service account)
    # Path may be absolute or relative to the backend/ directory.
    fcm_service_account_path: str = "firebase-service-account.json"
    # Optional override; if unset, read from service account JSON (project_id).
    fcm_project_id: str = ""

    # Bootstrap: allow POST /auth/register with role=admin when true (dev only)
    allow_admin_register: bool = False

    class Config:
        env_file = ".env"


settings = Settings()
