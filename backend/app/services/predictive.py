"""Niveau 3 — Prédiction panne (scaffold / mock avec exigence 30j de données)."""

import random
from datetime import datetime, timedelta
from sqlalchemy.orm import Session
from ..models import SensorReadingRow


def predict_breakdown(db: Session, vehicle_id: int, days_of_data: int) -> list[dict]:
    since = datetime.utcnow() - timedelta(days=days_of_data)
    count = (
        db.query(SensorReadingRow)
        .filter(SensorReadingRow.vehicle_id == vehicle_id, SensorReadingRow.recorded_at >= since)
        .count()
    )
    if count < 50:
        return [{
            "component": "Collecte insuffisante",
            "probability": 0.0,
            "estimated_days": 0,
            "nature": f"Minimum 30 jours de données requis ({count} lectures actuelles)",
            "disclaimer": "Prédiction basée sur les données — consultez un mécanicien.",
        }]
    components = [
        ("Système de refroidissement", "Thermostat ou pompe à eau", 14, 28),
        ("Batterie / alternateur", "Baisse tension progressive", 21, 35),
        ("Sonde lambda", "Mélange air/carburant", 30, 45),
    ]
    comp, nature, dmin, dmax = random.choice(components)
    return [{
        "component": comp,
        "probability": round(0.55 + random.random() * 0.35, 2),
        "estimated_days": random.randint(dmin, dmax),
        "nature": nature,
        "disclaimer": "Prédiction basée sur les données — consultez un mécanicien.",
    }]
