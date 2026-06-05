import uuid
from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)


def _unique_email(prefix: str) -> str:
    return f"{prefix}_{uuid.uuid4().hex[:8]}@autodiag.test"


def test_health():
    r = client.get("/health")
    assert r.status_code == 200
    assert r.json()["status"] == "ok"


def test_dtc_lookup_unknown():
    r = client.get("/api/v1/dtc/lookup/P9999")
    assert r.status_code == 200
    assert "code" in r.json()


def test_community_breakdowns():
    r = client.get("/api/v1/community/breakdowns?make=Toyota&model=Corolla")
    assert r.status_code == 200
    assert len(r.json()["top_failures"]) >= 1


def test_partners_health():
    r = client.get("/api/v1/partners/health")
    assert r.status_code == 200


def _register(email: str, role: str = "driver"):
    return client.post("/api/v1/auth/register", json={
        "email": email,
        "password": "testpass123",
        "full_name": "Test User",
        "role": role,
    })


def _login(email: str):
    return client.post("/api/v1/auth/login", data={
        "username": email,
        "password": "testpass123",
    })


def test_auth_register_mechanic():
    email = _unique_email("mech_test")
    r = _register(email, "mechanic")
    assert r.status_code == 200
    assert r.json()["role"] == "mechanic"
    token = _login(email).json()["access_token"]
    me = client.get("/api/v1/auth/me", headers={"Authorization": f"Bearer {token}"})
    assert me.status_code == 200
    assert me.json()["role"] == "mechanic"


def test_mechanic_customer_vehicle_flow():
    email = _unique_email("mech_flow")
    _register(email, "mechanic")
    token = _login(email).json()["access_token"]
    h = {"Authorization": f"Bearer {token}"}
    c = client.post("/api/v1/mechanic/customers", json={"full_name": "Jean Dupont", "phone": "0600000000"}, headers=h)
    assert c.status_code == 200
    cid = c.json()["id"]
    v = client.post("/api/v1/mechanic/vehicles", json={
        "customer_id": cid, "make": "Peugeot", "model": "308", "plate": "AB-123-CD",
    }, headers=h)
    assert v.status_code == 200
    vid = v.json()["id"]
    d = client.post("/api/v1/mechanic/diagnostics", json={
        "vehicle_id": vid, "dtc_codes": ["P0300"], "sensors": {"0x05": 98.0}, "health_score": 65,
    }, headers=h)
    assert d.status_code == 200
    hist = client.get(f"/api/v1/mechanic/vehicles/{vid}/diagnostics", headers=h)
    assert hist.status_code == 200
    assert len(hist.json()) >= 1


def test_fcm_token_and_alerts():
    email = _unique_email("fleet_mgr")
    _register(email, "fleet_manager")
    token = _login(email).json()["access_token"]
    h = {"Authorization": f"Bearer {token}"}
    r = client.post("/api/v1/notifications/fcm-token", json={"token": "demo-token-123"}, headers=h)
    assert r.status_code == 200
    alerts = client.get("/api/v1/notifications/alerts", headers=h)
    assert alerts.status_code == 200
