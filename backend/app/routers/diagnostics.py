from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from ..database import get_db
from ..models import User, Vehicle, DiagnosticSession
from ..schemas import DiagnosticRequest, DiagnosticOut
from ..auth import get_current_user
from ..services.expert_rules import evaluate_sensors, compute_health_score, interpret_dtcs
from ..services.notifications import notify_fleet_managers

router = APIRouter(prefix="/diagnostics", tags=["diagnostics"])


@router.post("/analyze", response_model=DiagnosticOut)
def analyze(
    body: DiagnosticRequest,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    vehicle = db.get(Vehicle, body.vehicle_id)
    brand = vehicle.make if vehicle else None
    alerts = evaluate_sensors(body.sensors)
    interpretations = interpret_dtcs(body.dtc_codes, brand)
    score = compute_health_score(len(body.dtc_codes), alerts)
    severity = "r" if any(a.get("level") == "critical" for a in alerts) else (
        "o" if alerts or body.dtc_codes else "g"
    )
    session = DiagnosticSession(
        vehicle_id=body.vehicle_id,
        dtc_codes=body.dtc_codes,
        sensor_snapshots=body.sensors,
        health_score=score,
    )
    db.add(session)
    if vehicle:
        vehicle.health_score = score
        critical_dtcs = [c for c in body.dtc_codes if c.startswith("P0")]
        has_critical = any(a.get("level") == "critical" for a in alerts)
        if has_critical or len(critical_dtcs) > 0 or score < 50:
            notify_fleet_managers(
                db,
                vehicle,
                alert_type="breakdown" if has_critical else "dtc",
                title=f"Alerte {vehicle.make} {vehicle.model}",
                body=f"DTC: {', '.join(body.dtc_codes[:3]) or 'capteurs critiques'} — score {score}",
                severity="r" if has_critical or score < 50 else "o",
            )
    db.commit()
    conf = 0.85 if interpretations and interpretations[0].get("confidence", 0) > 0.7 else 0.65
    return DiagnosticOut(
        health_score=score,
        severity=severity,
        interpretations=interpretations + [{"alerts": alerts}],
        confidence=conf,
    )
