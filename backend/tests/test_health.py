from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


def test_health_includes_firebase_auth_flag():
    r = client.get("/health")
    assert r.status_code == 200
    body = r.json()
    assert body["status"] == "ok"
    assert body["firebase_auth"] is True
