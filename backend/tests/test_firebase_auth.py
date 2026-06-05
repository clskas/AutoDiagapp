import uuid
from unittest.mock import patch

from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


def _unique_email(prefix: str) -> str:
    return f"{prefix}_{uuid.uuid4().hex[:8]}@autodiag.test"


def _mock_decoded(email: str, uid: str | None = None, provider: str = "google.com"):
    return {
        "uid": uid or f"firebase_{uuid.uuid4().hex[:12]}",
        "email": email,
        "name": "Social User",
        "firebase": {"sign_in_provider": provider},
    }


@patch("app.routers.auth.verify_firebase_id_token")
def test_firebase_auth_creates_user(mock_verify):
    email = _unique_email("firebase_new")
    mock_verify.return_value = _mock_decoded(email)

    r = client.post("/api/v1/auth/firebase", json={
        "id_token": "fake-token",
        "role": "driver",
        "full_name": "Jean Conducteur",
    })
    assert r.status_code == 200
    token = r.json()["access_token"]
    assert token

    me = client.get("/api/v1/auth/me", headers={"Authorization": f"Bearer {token}"})
    assert me.status_code == 200
    assert me.json()["email"] == email
    assert me.json()["full_name"] == "Jean Conducteur"
    assert me.json()["role"] == "driver"


@patch("app.routers.auth.verify_firebase_id_token")
def test_firebase_auth_existing_user_by_uid(mock_verify):
    email = _unique_email("firebase_uid")
    decoded = _mock_decoded(email)
    mock_verify.return_value = decoded

    first = client.post("/api/v1/auth/firebase", json={"id_token": "t1"})
    assert first.status_code == 200
    token1 = first.json()["access_token"]

    second = client.post("/api/v1/auth/firebase", json={"id_token": "t2"})
    assert second.status_code == 200
    token2 = second.json()["access_token"]

    me1 = client.get("/api/v1/auth/me", headers={"Authorization": f"Bearer {token1}"})
    me2 = client.get("/api/v1/auth/me", headers={"Authorization": f"Bearer {token2}"})
    assert me1.json()["id"] == me2.json()["id"]


@patch("app.routers.auth.verify_firebase_id_token")
def test_firebase_auth_links_email_account(mock_verify):
    email = _unique_email("firebase_link")
    reg = client.post("/api/v1/auth/register", json={
        "email": email,
        "password": "testpass123",
        "full_name": "Email User",
        "role": "mechanic",
    })
    assert reg.status_code == 200

    mock_verify.return_value = _mock_decoded(email)
    r = client.post("/api/v1/auth/firebase", json={"id_token": "link-token"})
    assert r.status_code == 200
    token = r.json()["access_token"]
    me = client.get("/api/v1/auth/me", headers={"Authorization": f"Bearer {token}"})
    assert me.status_code == 200
    assert me.json()["role"] == "mechanic"


@patch("app.routers.auth.verify_firebase_id_token")
def test_firebase_auth_invalid_token(mock_verify):
    mock_verify.side_effect = ValueError("Token Firebase invalide ou expiré")
    r = client.post("/api/v1/auth/firebase", json={"id_token": "bad"})
    assert r.status_code == 401


@patch("app.routers.auth.verify_firebase_id_token")
def test_firebase_auth_apple_provider(mock_verify):
    email = _unique_email("firebase_apple")
    mock_verify.return_value = _mock_decoded(email, provider="apple.com")
    r = client.post("/api/v1/auth/firebase", json={"id_token": "apple-token", "role": "fleet_manager"})
    assert r.status_code == 200
    token = r.json()["access_token"]
    me = client.get("/api/v1/auth/me", headers={"Authorization": f"Bearer {token}"})
    assert me.json()["role"] == "fleet"
