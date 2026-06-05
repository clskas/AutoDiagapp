"""Niveau 2 — Isolation Forest sur séries temporelles."""

import numpy as np
from sklearn.ensemble import IsolationForest


def detect_anomalies(series: dict[str, list[float]]) -> list[dict]:
    results = []
    for pid, values in series.items():
        if len(values) < 10:
            continue
        X = np.array(values).reshape(-1, 1)
        clf = IsolationForest(contamination=0.1, random_state=42)
        preds = clf.fit_predict(X)
        anomaly_idx = [i for i, p in enumerate(preds) if p == -1]
        if anomaly_idx:
            results.append({
                "pid": pid,
                "anomaly_count": len(anomaly_idx),
                "latest_value": float(values[-1]),
                "severity": "warning" if len(anomaly_idx) < 3 else "critical",
            })
    return results
