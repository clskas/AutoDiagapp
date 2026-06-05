from datetime import datetime, timedelta

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy import func
from sqlalchemy.orm import Session

from ..auth import require_admin
from ..config import settings
from ..database import get_db
from ..models import (
    User,
    Fleet,
    Vehicle,
    FleetAlert,
    DiagnosticSession,
    MechanicFeedback,
    UserSubscription,
)
from ..schemas import (
    AdminDashboardOut,
    AdminUserOut,
    AdminUserUpdate,
    AdminSubscriptionOut,
)
from ..services.firebase_auth import _resolve_service_account_path

router = APIRouter(prefix="/admin", tags=["admin"])

VALID_ROLES = ("driver", "mechanic", "fleet", "admin")


@router.get("/dashboard", response_model=AdminDashboardOut)
def dashboard(_admin: User = Depends(require_admin), db: Session = Depends(get_db)):
    today_start = datetime.utcnow().replace(hour=0, minute=0, second=0, microsecond=0)
    return AdminDashboardOut(
        user_count=db.query(User).count(),
        fleet_count=db.query(Fleet).count(),
        vehicle_count=db.query(Vehicle).count(),
        alerts_today=db.query(FleetAlert).filter(FleetAlert.created_at >= today_start).count(),
        diagnostics_count=db.query(DiagnosticSession).count(),
    )


@router.get("/users", response_model=list[AdminUserOut])
def list_users(
    _admin: User = Depends(require_admin),
    db: Session = Depends(get_db),
    skip: int = Query(0, ge=0),
    limit: int = Query(50, ge=1, le=200),
):
    users = db.query(User).order_by(User.id.desc()).offset(skip).limit(limit).all()
    return users


@router.patch("/users/{user_id}", response_model=AdminUserOut)
def update_user(
    user_id: int,
    body: AdminUserUpdate,
    admin: User = Depends(require_admin),
    db: Session = Depends(get_db),
):
    user = db.get(User, user_id)
    if not user:
        raise HTTPException(404, "Utilisateur introuvable")
    if user.id == admin.id and body.is_active is False:
        raise HTTPException(400, "Impossible de suspendre votre propre compte")
    if body.role is not None:
        if body.role not in VALID_ROLES:
            raise HTTPException(400, "Rôle invalide")
        user.role = body.role
    if body.is_active is not None:
        user.is_active = body.is_active
    db.commit()
    db.refresh(user)
    return user


@router.get("/fleets")
def list_fleets(_admin: User = Depends(require_admin), db: Session = Depends(get_db)):
    fleets = db.query(Fleet).order_by(Fleet.id).all()
    result = []
    for f in fleets:
        manager = db.get(User, f.manager_id)
        vehicle_count = db.query(Vehicle).filter(Vehicle.fleet_id == f.id).count()
        active_alerts = (
            db.query(FleetAlert)
            .filter(FleetAlert.fleet_id == f.id, FleetAlert.read.is_(False))
            .count()
        )
        result.append(
            {
                "id": f.id,
                "name": f.name,
                "manager_email": manager.email if manager else None,
                "vehicle_count": vehicle_count,
                "max_vehicles": f.max_vehicles,
                "active_alerts": active_alerts,
            }
        )
    return result


@router.get("/alerts")
def list_alerts(
    _admin: User = Depends(require_admin),
    db: Session = Depends(get_db),
    limit: int = Query(50, ge=1, le=200),
):
    alerts = db.query(FleetAlert).order_by(FleetAlert.created_at.desc()).limit(limit).all()
    return [
        {
            "id": a.id,
            "fleet_id": a.fleet_id,
            "vehicle_id": a.vehicle_id,
            "alert_type": a.alert_type,
            "title": a.title,
            "body": a.body,
            "severity": a.severity,
            "read": a.read,
            "created_at": a.created_at.isoformat(),
        }
        for a in alerts
    ]


@router.get("/diagnostics/stats")
def diagnostics_stats(
    _admin: User = Depends(require_admin),
    db: Session = Depends(get_db),
    days: int = Query(30, ge=1, le=90),
):
    since = datetime.utcnow() - timedelta(days=days)
    rows = (
        db.query(func.date(DiagnosticSession.started_at), func.count(DiagnosticSession.id))
        .filter(DiagnosticSession.started_at >= since)
        .group_by(func.date(DiagnosticSession.started_at))
        .order_by(func.date(DiagnosticSession.started_at))
        .all()
    )
    return [{"date": str(day), "count": count} for day, count in rows]


@router.get("/ml/feedback")
def ml_feedback(
    _admin: User = Depends(require_admin),
    db: Session = Depends(get_db),
    limit: int = Query(50, ge=1, le=200),
):
    items = db.query(MechanicFeedback).order_by(MechanicFeedback.created_at.desc()).limit(limit).all()
    return [
        {
            "id": fb.id,
            "vehicle_id": fb.vehicle_id,
            "prediction_id": fb.prediction_id,
            "was_correct": fb.was_correct,
            "notes": fb.notes,
            "created_at": fb.created_at.isoformat(),
        }
        for fb in items
    ]


@router.get("/system")
def system_info(_admin: User = Depends(require_admin)):
    firebase_configured = _resolve_service_account_path().is_file()
    return {
        "status": "ok",
        "version": "1.0.0",
        "app_name": settings.app_name,
        "firebase_configured": firebase_configured,
        "database": "sqlite" if settings.database_url.startswith("sqlite") else "postgresql",
    }


@router.get("/subscriptions", response_model=list[AdminSubscriptionOut])
def list_subscriptions(_admin: User = Depends(require_admin), db: Session = Depends(get_db)):
    subs = db.query(UserSubscription).order_by(UserSubscription.updated_at.desc()).all()
    result = []
    for sub in subs:
        user = db.get(User, sub.user_id)
        result.append(
            AdminSubscriptionOut(
                user_id=sub.user_id,
                user_email=user.email if user else "",
                plan_id=sub.plan_id,
                status=sub.status,
                expires_at=sub.expires_at,
                updated_at=sub.updated_at,
            )
        )
    return result
