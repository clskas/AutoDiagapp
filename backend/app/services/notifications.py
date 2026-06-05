import logging
import json
from datetime import datetime, timezone
from pathlib import Path
from sqlalchemy.orm import Session
import httpx
from ..config import settings
from ..models import Fleet, FleetAlert, DeviceToken, Vehicle, User

logger = logging.getLogger(__name__)


_FCM_SCOPE = "https://www.googleapis.com/auth/firebase.messaging"
_FCM_TOKEN_CACHE: dict[str, object] = {"access_token": None, "expiry": None}


def _backend_root() -> Path:
    # notifications.py -> services -> app -> backend
    return Path(__file__).resolve().parents[2]


def _resolve_service_account_path() -> Path:
    p = Path(settings.fcm_service_account_path or "").expanduser()
    if not p.is_absolute():
        p = _backend_root() / p
    return p


def _load_service_account_project_id(service_account_path: Path) -> str | None:
    try:
        data = json.loads(service_account_path.read_text(encoding="utf-8"))
        pid = data.get("project_id")
        return pid if isinstance(pid, str) and pid.strip() else None
    except Exception as e:
        logger.warning("FCM service account read failed: %s", e)
        return None


def _get_fcm_access_token(service_account_path: Path) -> str | None:
    """
    Returns a bearer token for FCM HTTP v1, cached until credential expiry.
    """
    cached_token = _FCM_TOKEN_CACHE.get("access_token")
    cached_expiry = _FCM_TOKEN_CACHE.get("expiry")
    now = datetime.now(timezone.utc)
    if isinstance(cached_token, str) and cached_token and isinstance(cached_expiry, datetime):
        if cached_expiry.tzinfo is None:
            cached_expiry = cached_expiry.replace(tzinfo=timezone.utc)
        # Refresh a bit early to avoid edge-of-expiry failures.
        if (cached_expiry - now).total_seconds() > 60:
            return cached_token

    try:
        from google.oauth2 import service_account
        from google.auth.transport.requests import Request

        creds = service_account.Credentials.from_service_account_file(
            str(service_account_path),
            scopes=[_FCM_SCOPE],
        )
        creds.refresh(Request())

        token = getattr(creds, "token", None)
        expiry = getattr(creds, "expiry", None)
        if isinstance(expiry, datetime) and expiry.tzinfo is None:
            expiry = expiry.replace(tzinfo=timezone.utc)
        if isinstance(token, str) and token:
            _FCM_TOKEN_CACHE["access_token"] = token
            _FCM_TOKEN_CACHE["expiry"] = expiry
            return token
        return None
    except Exception as e:
        logger.warning("FCM access token generation failed: %s", e)
        return None


def _send_fcm(token: str, title: str, body: str) -> bool:
    """
    Send a single FCM push notification via HTTP v1.

    Backward-compat / safety: if service account isn't configured or is missing,
    this is a no-op (returns False) but does not raise.
    """
    service_account_path = _resolve_service_account_path()
    if not service_account_path.exists():
        return False

    project_id = (settings.fcm_project_id or "").strip() or _load_service_account_project_id(service_account_path)
    if not project_id:
        return False

    access_token = _get_fcm_access_token(service_account_path)
    if not access_token:
        return False

    try:
        r = httpx.post(
            f"https://fcm.googleapis.com/v1/projects/{project_id}/messages:send",
            headers={
                "Authorization": f"Bearer {access_token}",
                "Content-Type": "application/json; charset=UTF-8",
            },
            json={
                "message": {
                    "token": token,
                    "notification": {"title": title, "body": body},
                }
            },
            timeout=5,
        )
        if r.status_code >= 400:
            logger.warning("FCM v1 push failed (%s): %s", r.status_code, r.text)
            return False
        return True
    except Exception as e:
        logger.warning("FCM v1 push failed: %s", e)
        return False


def notify_fleet_managers(
    db: Session,
    vehicle: Vehicle,
    *,
    alert_type: str,
    title: str,
    body: str,
    severity: str = "o",
) -> list[FleetAlert]:
    """Create fleet alerts and optionally push via FCM."""
    alerts: list[FleetAlert] = []
    managers: list[User] = []

    if vehicle.fleet_id:
        fleet = db.get(Fleet, vehicle.fleet_id)
        if fleet:
            mgr = db.get(User, fleet.manager_id)
            if mgr and mgr.role == "fleet":
                managers.append(mgr)

    if not managers:
        return alerts

    for mgr in managers:
        alert = FleetAlert(
            fleet_id=vehicle.fleet_id,
            vehicle_id=vehicle.id,
            manager_id=mgr.id,
            alert_type=alert_type,
            title=title,
            body=body,
            severity=severity,
        )
        db.add(alert)
        alerts.append(alert)

        tokens = db.query(DeviceToken).filter(DeviceToken.user_id == mgr.id).all()
        for dt in tokens:
            _send_fcm(dt.token, title, body)

    return alerts
