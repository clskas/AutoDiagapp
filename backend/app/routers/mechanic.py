from datetime import datetime
from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from ..database import get_db
from ..models import User, Customer, Vehicle, DiagnosticSession
from ..schemas import (
    CustomerCreate, CustomerOut, MechanicVehicleCreate, MechanicVehicleOut,
    MechanicDiagnosticSave, DiagnosticSessionOut,
)
from ..auth import get_current_user
from ..services.expert_rules import evaluate_sensors, compute_health_score

router = APIRouter(prefix="/mechanic", tags=["mechanic"])


def _require_mechanic(user: User) -> None:
    if user.role != "mechanic":
        raise HTTPException(403, "Accès réservé aux mécaniciens")


@router.get("/customers", response_model=list[CustomerOut])
def list_customers(user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    _require_mechanic(user)
    return db.query(Customer).filter(Customer.mechanic_id == user.id).all()


@router.post("/customers", response_model=CustomerOut)
def create_customer(
    body: CustomerCreate,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    _require_mechanic(user)
    c = Customer(mechanic_id=user.id, full_name=body.full_name, phone=body.phone, email=body.email)
    db.add(c)
    db.commit()
    db.refresh(c)
    return c


@router.get("/vehicles", response_model=list[MechanicVehicleOut])
def list_vehicles(
    q: str | None = Query(None, description="Recherche plaque/modèle/client"),
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    _require_mechanic(user)
    vehicles = db.query(Vehicle).filter(Vehicle.mechanic_id == user.id).all()
    out = []
    for v in vehicles:
        customer_name = ""
        if v.customer_id:
            cust = db.get(Customer, v.customer_id)
            customer_name = cust.full_name if cust else ""
        last_sess = (
            db.query(DiagnosticSession)
            .filter(DiagnosticSession.vehicle_id == v.id)
            .order_by(DiagnosticSession.started_at.desc())
            .first()
        )
        entry = MechanicVehicleOut(
            id=v.id,
            customer_id=v.customer_id,
            customer_name=customer_name,
            make=v.make,
            model=v.model,
            year=v.year,
            plate=v.plate,
            mileage=v.mileage,
            health_score=v.health_score,
            last_session_at=last_sess.started_at if last_sess else None,
        )
        if q:
            needle = q.lower()
            hay = f"{customer_name} {v.plate} {v.make} {v.model}".lower()
            if needle not in hay:
                continue
        out.append(entry)
    return out


@router.post("/vehicles", response_model=MechanicVehicleOut)
def create_vehicle(
    body: MechanicVehicleCreate,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    _require_mechanic(user)
    customer_id = body.customer_id
    customer_name = body.customer_name
    if customer_id:
        cust = db.get(Customer, customer_id)
        if not cust or cust.mechanic_id != user.id:
            raise HTTPException(400, "Client introuvable")
        customer_name = cust.full_name
    elif customer_name:
        cust = Customer(mechanic_id=user.id, full_name=customer_name)
        db.add(cust)
        db.flush()
        customer_id = cust.id

    v = Vehicle(
        owner_id=user.id,
        mechanic_id=user.id,
        customer_id=customer_id,
        make=body.make,
        model=body.model,
        year=body.year,
        plate=body.plate,
        mileage=body.mileage,
    )
    db.add(v)
    db.commit()
    db.refresh(v)
    return MechanicVehicleOut(
        id=v.id,
        customer_id=v.customer_id,
        customer_name=customer_name,
        make=v.make,
        model=v.model,
        year=v.year,
        plate=v.plate,
        mileage=v.mileage,
        health_score=v.health_score,
    )


@router.get("/vehicles/{vehicle_id}/diagnostics", response_model=list[DiagnosticSessionOut])
def vehicle_diagnostics(
    vehicle_id: int,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    _require_mechanic(user)
    v = db.get(Vehicle, vehicle_id)
    if not v or v.mechanic_id != user.id:
        raise HTTPException(404, "Véhicule introuvable")
    return (
        db.query(DiagnosticSession)
        .filter(DiagnosticSession.vehicle_id == vehicle_id)
        .order_by(DiagnosticSession.started_at.desc())
        .limit(50)
        .all()
    )


@router.post("/diagnostics", response_model=DiagnosticSessionOut)
def save_diagnostic(
    body: MechanicDiagnosticSave,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    _require_mechanic(user)
    v = db.get(Vehicle, body.vehicle_id)
    if not v or v.mechanic_id != user.id:
        raise HTTPException(404, "Véhicule introuvable")
    alerts = evaluate_sensors(body.sensors)
    score = body.health_score or compute_health_score(len(body.dtc_codes), alerts)
    session = DiagnosticSession(
        vehicle_id=body.vehicle_id,
        mechanic_id=user.id,
        dtc_codes=body.dtc_codes,
        sensor_snapshots=body.sensors,
        health_score=score,
        notes=body.notes,
        ended_at=datetime.utcnow(),
    )
    v.health_score = score
    db.add(session)
    db.commit()
    db.refresh(session)
    return session
