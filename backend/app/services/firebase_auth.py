import json
import logging
from pathlib import Path

from ..config import settings

logger = logging.getLogger(__name__)

_firebase_initialized = False


def _backend_root() -> Path:
    return Path(__file__).resolve().parents[2]


def _resolve_service_account_path() -> Path:
    p = Path(settings.fcm_service_account_path or "").expanduser()
    if not p.is_absolute():
        p = _backend_root() / p
    return p


def _init_firebase() -> bool:
    global _firebase_initialized
    if _firebase_initialized:
        return True
    path = _resolve_service_account_path()
    if not path.is_file():
        logger.warning("Firebase service account not found at %s", path)
        return False
    try:
        import firebase_admin
        from firebase_admin import credentials

        if not firebase_admin._apps:
            cred = credentials.Certificate(str(path))
            firebase_admin.initialize_app(cred)
        _firebase_initialized = True
        return True
    except Exception as e:
        logger.warning("Firebase Admin init failed: %s", e)
        return False


def verify_firebase_id_token(id_token: str) -> dict:
    """
    Verify a Firebase ID token and return decoded claims.
    Raises ValueError on invalid or expired tokens.
    """
    if not _init_firebase():
        path = _resolve_service_account_path()
        raise ValueError(
            f"Firebase non configuré sur le serveur — fichier service account introuvable ({path.name}). "
            "Copiez firebase-service-account.json dans backend/ et redémarrez uvicorn."
        )
    from firebase_admin import auth as firebase_auth

    return firebase_auth.verify_id_token(id_token)


def auth_provider_from_token(decoded: dict) -> str:
    firebase_meta = decoded.get("firebase") or {}
    sign_in_provider = firebase_meta.get("sign_in_provider", "")
    if "apple" in sign_in_provider:
        return "apple"
    if "google" in sign_in_provider:
        return "google"
    return "google"
