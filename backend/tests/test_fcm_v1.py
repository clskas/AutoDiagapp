from pathlib import Path


def test_send_fcm_skips_when_service_account_missing(monkeypatch):
    from app.services import notifications as notif

    missing = Path("does-not-exist.json")
    monkeypatch.setattr(notif, "_resolve_service_account_path", lambda: missing)

    assert notif._send_fcm("demo-token", "t", "b") is False


def test_send_fcm_v1_posts_to_fcm(monkeypatch, tmp_path):
    from app.services import notifications as notif

    sa_path = tmp_path / "sa.json"
    sa_path.write_text('{"project_id":"my-proj"}', encoding="utf-8")
    monkeypatch.setattr(notif, "_resolve_service_account_path", lambda: sa_path)
    monkeypatch.setattr(notif, "_get_fcm_access_token", lambda _p: "ya29.test-token")

    called = {}

    def fake_post(url, headers=None, json=None, timeout=None):
        called["url"] = url
        called["headers"] = headers or {}
        called["json"] = json
        called["timeout"] = timeout

        class Resp:
            status_code = 200
            text = "ok"

        return Resp()

    monkeypatch.setattr(notif.httpx, "post", fake_post)

    ok = notif._send_fcm("device-token-1", "Hello", "World")
    assert ok is True
    assert called["url"].endswith("/v1/projects/my-proj/messages:send")
    assert called["headers"]["Authorization"].startswith("Bearer ")
    assert called["json"]["message"]["token"] == "device-token-1"

