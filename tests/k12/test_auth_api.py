"""K12 parent login with one-time verification codes."""

from __future__ import annotations

from pathlib import Path

import pytest

pytest.importorskip("fastapi")
from fastapi import FastAPI
from fastapi.testclient import TestClient


@pytest.fixture
def client(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> TestClient:
    from deeptutor.api.routers import k12 as k12_router
    from deeptutor.k12.auth import AuthStore

    store = AuthStore(tmp_path / "auth")
    monkeypatch.setattr(k12_router, "get_auth_store", lambda: store)
    app = FastAPI()
    app.include_router(k12_router.router, prefix="/api/k12")
    return TestClient(app)


def test_send_code_and_login(client: TestClient):
    sent = client.post(
        "/api/k12/auth/send-code",
        json={"account": "13800138000", "channel": "phone"},
    )
    assert sent.status_code == 200
    payload = sent.json()
    assert payload["sent"] is True
    assert payload["expires_in"] == 300
    code = payload["preview_code"]
    assert len(code) == 6
    assert code.isdigit()

    bad = client.post(
        "/api/k12/auth/login",
        json={"account": "13800138000", "code": "000000"},
    )
    assert bad.status_code == 401

    ok = client.post(
        "/api/k12/auth/login",
        json={"account": "13800138000", "code": code},
    )
    assert ok.status_code == 200
    body = ok.json()
    assert body["account"] == "13800138000"
    assert body["token"]
    assert body["student_id"]


def test_send_code_rejects_invalid_phone(client: TestClient):
    response = client.post(
        "/api/k12/auth/send-code",
        json={"account": "123", "channel": "phone"},
    )
    assert response.status_code == 400
