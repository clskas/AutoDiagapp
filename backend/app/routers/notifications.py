from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from ..database import get_db
from ..models import User, DeviceToken, FleetAlert
from ..schemas import FcmTokenRegister, FleetAlertOut
from ..auth import get_current_user

router = APIRouter(prefix="/notifications", tags=["notifications"])


@router.post("/fcm-token")
def register_fcm_token(
    body: FcmTokenRegister,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    existing = db.query(DeviceToken).filter(DeviceToken.token == body.token).first()
    if existing:
        existing.user_id = user.id
        existing.platform = body.platform
    else:
        db.add(DeviceToken(user_id=user.id, token=body.token, platform=body.platform))
    db.commit()
    return {"registered": True}


@router.get("/alerts", response_model=list[FleetAlertOut])
def list_alerts(
    unread_only: bool = Query(False),
    severity: str | None = Query(None),
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    q = db.query(FleetAlert).filter(FleetAlert.manager_id == user.id)
    if unread_only:
        q = q.filter(FleetAlert.read == False)  # noqa: E712
    if severity:
        q = q.filter(FleetAlert.severity == severity)
    return q.order_by(FleetAlert.created_at.desc()).limit(100).all()


@router.patch("/alerts/{alert_id}/read")
def mark_alert_read(
    alert_id: int,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    alert = db.get(FleetAlert, alert_id)
    if alert and alert.manager_id == user.id:
        alert.read = True
        db.commit()
    return {"ok": True}
