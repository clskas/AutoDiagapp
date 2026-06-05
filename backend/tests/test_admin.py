"""Tests for admin API routes."""
import uuid

import pytest
from fastapi.testclient import TestClient

from app.main import app
from app.auth import hash_password
from app.database import SessionLocal
from app.models import User

client = TestClient(app)


def _unique_email(prefix: str) -> str:
    return f"{prefix}_{uuid.uuid4().hex[:8]}@autodiag.test"


def _create_admin(email: str, password: str = "adminpass123") -> User:
    db = SessionLocal()
    try:
        user = User(
            email=email,
            hashed_password=hash_password(password),
            full_name="Admin Test",
            role="admin",
            is_active=True,
        )
        db.add(user)
        db.commit()
        db.refresh(user)
        return user
    finally:
        db.close()


def _login(email: str, password: str = "adminpass123") -> str:
    r = client.post("/api/v1/auth/login", data={"username": email, "password": password})
    assert r.status_code == 200
    return r.json()["access_token"]


def test_admin_dashboard_requires_admin():
    email = _unique_email("driver_admin")
    client.post("/api/v1/auth/register", json={
        "email": email, "password": "testpass123", "role": "driver",
    })
    token = _login(email, "testpass123")
    r = client.get("/admin/dashboard", headers={"Authorization": f"Bearer {token}"})
    assert r.status_code == 403


def test_admin_dashboard_ok():
    email = _unique_email("admin_dash")
    _create_admin(email)
    token = _login(email)
    r = client.get("/admin/dashboard", headers={"Authorization": f"Bearer {token}"})
    assert r.status_code == 200
    data = r.json()
    assert "user_count" in data
    assert "vehicle_count" in data


def test_admin_list_users():
    email = _unique_email("admin_users")
    _create_admin(email)
    token = _login(email)
    r = client.get("/admin/users", headers={"Authorization": f"Bearer {token}"})
    assert r.status_code == 200
    assert isinstance(r.json(), list)


def test_admin_update_user_role():
    admin_email = _unique_email("admin_patch")
    target_email = _unique_email("target_user")
    admin = _create_admin(admin_email)
    reg = client.post("/api/v1/auth/register", json={
        "email": target_email, "password": "testpass123", "role": "driver",
    })
    target_id = reg.json()["id"]
    token = _login(admin_email)
    r = client.patch(
        f"/admin/users/{target_id}",
        json={"role": "mechanic"},
        headers={"Authorization": f"Bearer {token}"},
    )
    assert r.status_code == 200
    assert r.json()["role"] == "mechanic"


def test_subscriptions_plans_public():
    r = client.get("/api/v1/subscriptions/plans")
    assert r.status_code == 200
    plans = r.json()
    assert len(plans) >= 3
    ids = {p["id"] for p in plans}
    assert "free" in ids and "pro" in ids


def test_subscriptions_verify_stub():
    email = _unique_email("sub_user")
    client.post("/api/v1/auth/register", json={
        "email": email, "password": "testpass123", "role": "mechanic",
    })
    token = _login(email, "testpass123")
    r = client.post(
        "/api/v1/subscriptions/verify",
        json={"plan_id": "pro", "store": "google_play", "receipt_token": "dev"},
        headers={"Authorization": f"Bearer {token}"},
    )
    assert r.status_code == 200
    assert r.json()["status"] == "active"
    me = client.get("/api/v1/subscriptions/me", headers={"Authorization": f"Bearer {token}"})
    assert me.json()["plan_id"] == "pro"


def test_register_admin_rejected_by_default():
    email = _unique_email("bad_admin")
    r = client.post("/api/v1/auth/register", json={
        "email": email, "password": "testpass123", "role": "admin",
    })
    assert r.status_code == 400
