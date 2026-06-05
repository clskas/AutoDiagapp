from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from ..database import get_db
from ..models import User, MechanicFeedback
from ..schemas import AnomalyRequest, AnomalyOut, PredictionRequest, PredictionOut
from ..auth import get_current_user
from ..services.anomaly_detection import detect_anomalies
from ..services.predictive import predict_breakdown

router = APIRouter(prefix="/ml", tags=["ml"])


@router.post("/anomaly", response_model=AnomalyOut)
def anomaly(body: AnomalyRequest, user: User = Depends(get_current_user)):
    return AnomalyOut(anomalies=detect_anomalies(body.series))


@router.post("/predict", response_model=list[PredictionOut])
def predict(
    body: PredictionRequest,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    preds = predict_breakdown(db, body.vehicle_id, body.days_of_data)
    return [PredictionOut(**p) for p in preds]


@router.post("/feedback")
def mechanic_feedback(
    vehicle_id: int,
    prediction_id: str,
    was_correct: bool,
    notes: str = "",
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    fb = MechanicFeedback(
        vehicle_id=vehicle_id,
        prediction_id=prediction_id,
        was_correct=was_correct,
        notes=notes,
    )
    db.add(fb)
    db.commit()
    return {"status": "ok", "message": "Feedback enregistré pour amélioration du modèle"}
