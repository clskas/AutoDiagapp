from datetime import datetime
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from ..database import get_db
from ..models import User, SyncQueueItem, Vehicle, Customer, DiagnosticSession
from ..schemas import SyncPush
from ..auth import get_current_user
from ..services.expert_rules import evaluate_sensors, compute_health_score
from ..services.notifications import notify_fleet_managers

router = APIRouter(prefix="/sync", tags=["sync"])


def _process_sync_item(item: dict, user: User, db: Session) -> None:
    item_type = item.get("type", "unknown")
    if item_type == "diagnostic_save":
        vehicle_id = item.get("vehicle_id")
        if not vehicle_id:
            return
        vehicle = db.get(Vehicle, int(vehicle_id))
        if not vehicle:
            return
        dtc_codes = item.get("dtc_codes", [])
        sensors = item.get("sensors", {})
        alerts = evaluate_sensors(sensors)
        score = item.get("health_score") or compute_health_score(len(dtc_codes), alerts)
        session = DiagnosticSession(
            vehicle_id=vehicle.id,
            mechanic_id=user.id if user.role == "mechanic" else None,
            dtc_codes=dtc_codes,
            sensor_snapshots=sensors,
            health_score=score,
            notes=item.get("notes", ""),
            ended_at=datetime.utcnow(),
        )
        vehicle.health_score = score
        db.add(session)
        if any(a.get("level") == "critical" for a in alerts) or score < 50:
            notify_fleet_managers(
                db, vehicle,
                alert_type="breakdown",
                title=f"Alerte sync {vehicle.make} {vehicle.model}",
                body=f"Score {score} — {', '.join(dtc_codes[:3])}",
                severity="r" if score < 50 else "o",
            )
    elif item_type == "mechanic_dossier":
        customer_name = item.get("customer_name", "")
        customer_id = item.get("customer_id")
        if not customer_id and customer_name and user.role == "mechanic":
            cust = Customer(mechanic_id=user.id, full_name=customer_name)
            db.add(cust)
            db.flush()
            customer_id = cust.id
        v = Vehicle(
            owner_id=user.id,
            mechanic_id=user.id if user.role == "mechanic" else None,
            customer_id=customer_id,
            make=item.get("make", ""),
            model=item.get("model", ""),
            year=item.get("year", 2010),
            plate=item.get("plate", ""),
            mileage=item.get("mileage", 0),
        )
        db.add(v)


@router.post("/push")
def sync_push(body: SyncPush, user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    for item in body.items:
        try:
            _process_sync_item(item, user, db)
        except Exception:
            pass
        db.add(SyncQueueItem(
            user_id=user.id,
            payload_type=item.get("type", "unknown"),
            payload=item,
            synced=True,
        ))
    db.commit()
    return {"synced": len(body.items)}


@router.get("/pending")
def sync_pending(user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    rows = db.query(SyncQueueItem).filter(
        SyncQueueItem.user_id == user.id,
        SyncQueueItem.synced == False,
    ).all()
    return [{"id": r.id, "type": r.payload_type, "payload": r.payload} for r in rows]
