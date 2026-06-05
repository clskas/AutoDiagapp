"""Niveau 1 — Moteur diagnostic par règles expertes."""

PID_THRESHOLDS = {
    "0x05": {"label": "Température liquide refroidissement", "min": 70, "max": 95, "critical": 105},
    "0x0C": {"label": "RPM", "min": 600, "max": 6000, "low": 500, "high": 6500},
    "0x42": {"label": "Tension batterie", "min": 12.4, "max": 14.8, "low": 12.0, "high": 15.0},
    "0x2F": {"label": "Carburant", "min": 10, "max": 100, "low": 10},
    "0x5C": {"label": "Température huile", "min": 80, "max": 120, "critical": 130},
}


def evaluate_sensors(sensors: dict[str, float]) -> list[dict]:
    alerts = []
    temp = sensors.get("temp") or sensors.get("0x05")
    if temp is not None:
        if temp > 108:
            alerts.append({"pid": "0x05", "level": "critical", "message": "Surchauffe critique — arrêtez le véhicule"})
        elif temp > 100:
            alerts.append({"pid": "0x05", "level": "warning", "message": "Température élevée — surveillez le moteur"})
    bat = sensors.get("battery") or sensors.get("0x42")
    if bat is not None and bat < 12.0:
        alerts.append({"pid": "0x42", "level": "warning", "message": "Tension batterie basse"})
    rpm = sensors.get("rpm") or sensors.get("0x0C")
    if rpm is not None and rpm > 6500:
        alerts.append({"pid": "0x0C", "level": "warning", "message": "Régime moteur excessif"})
    return alerts


def compute_health_score(dtc_count: int, alerts: list[dict]) -> int:
    score = 100
    score -= min(dtc_count * 12, 48)
    critical = sum(1 for a in alerts if a.get("level") == "critical")
    warning = sum(1 for a in alerts if a.get("level") == "warning")
    score -= critical * 20
    score -= warning * 8
    return max(15, min(100, score))


def interpret_dtcs(codes: list[str], brand: str | None = None) -> list[dict]:
    from .dtc_loader import lookup

    out = []
    for code in codes:
        row = lookup(code.upper(), brand)
        if row:
            out.append({
                "code": code,
                "title": row["title"],
                "causes": row.get("causes", []),
                "recommendation": row.get("recommendation", ""),
                "severity": row.get("severity", "o"),
                "confidence": row.get("confidence", 0.75),
            })
        else:
            out.append({
                "code": code,
                "title": f"Code {code}",
                "causes": ["Cause non référencée dans la base locale"],
                "recommendation": "Consultez un mécanicien",
                "severity": "o",
                "confidence": 0.5,
            })
    return out
