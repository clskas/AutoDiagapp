from datetime import datetime
from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from ..database import get_db
from ..models import User, Vehicle, FleetAlert
from ..schemas import FleetVehicleSummary
from ..auth import get_current_user

router = APIRouter(prefix="/fleet", tags=["fleet"])


@router.get("/dashboard", response_model=list[FleetVehicleSummary])
def fleet_dashboard(
    score_lt: int | None = Query(None, description="Filtre score < N"),
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    if user.role not in ("fleet", "mechanic", "driver"):
        pass
    q = db.query(Vehicle).filter(Vehicle.fleet_id.isnot(None))
    if user.role == "driver":
        q = db.query(Vehicle).filter(Vehicle.owner_id == user.id)
    vehicles = q.limit(500).all()
    out = []
    for v in vehicles:
        score = v.health_score
        if score_lt is not None and score >= score_lt:
            continue
        unread = db.query(FleetAlert).filter(
            FleetAlert.vehicle_id == v.id,
            FleetAlert.manager_id == user.id,
            FleetAlert.read == False,  # noqa: E712
        ).count()
        alerts = unread if unread > 0 else (1 if score < 60 else 0)
        out.append(FleetVehicleSummary(
            id=v.id,
            name=f"{v.make} {v.model} ({v.plate or v.id})",
            health_score=score,
            last_connection=v.last_connected_at,
            active_alerts=alerts,
        ))
    return out


@router.post("/report/monthly")
def monthly_report(user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    vehicles = db.query(Vehicle).filter(Vehicle.owner_id == user.id).all()
    return {
        "month": datetime.utcnow().strftime("%Y-%m"),
        "vehicle_count": len(vehicles),
        "avg_health": sum(v.health_score for v in vehicles) // max(len(vehicles), 1),
        "critical_count": sum(1 for v in vehicles if v.health_score < 60),
        "disclaimer": "Rapport indicatif pour planification maintenance.",
    }
