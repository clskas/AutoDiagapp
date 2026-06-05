from datetime import datetime
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from ..database import get_db
from ..models import User, Vehicle
from ..schemas import VehicleCreate, VehicleOut
from ..auth import get_current_user

router = APIRouter(prefix="/vehicles", tags=["vehicles"])


@router.get("", response_model=list[VehicleOut])
def list_vehicles(user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    return db.query(Vehicle).filter(Vehicle.owner_id == user.id).all()


@router.post("", response_model=VehicleOut)
def create_vehicle(
    body: VehicleCreate,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    v = Vehicle(owner_id=user.id, **body.model_dump())
    db.add(v)
    db.commit()
    db.refresh(v)
    return v


@router.get("/{vehicle_id}", response_model=VehicleOut)
def get_vehicle(vehicle_id: int, user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    v = db.get(Vehicle, vehicle_id)
    if not v or v.owner_id != user.id:
        raise HTTPException(404, "Véhicule introuvable")
    return v


@router.patch("/{vehicle_id}/heartbeat", response_model=VehicleOut)
def heartbeat(vehicle_id: int, user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    v = db.get(Vehicle, vehicle_id)
    if not v or v.owner_id != user.id:
        raise HTTPException(404, "Véhicule introuvable")
    v.last_connected_at = datetime.utcnow()
    db.commit()
    db.refresh(v)
    return v
