"""K12 wrong-question REST API."""

from __future__ import annotations

from pathlib import Path

import pytest

pytest.importorskip("fastapi")
from fastapi import FastAPI
from fastapi.testclient import TestClient

from deeptutor.capabilities.k12.exam.error_store import ErrorStore


@pytest.fixture
def client(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> TestClient:
    from deeptutor.api.routers import k12 as k12_router

    store = ErrorStore(tmp_path / "errors")
    monkeypatch.setattr(k12_router, "get_error_store", lambda: store)
    monkeypatch.setattr(k12_router, "current_student_id", lambda: "stu-1")
    app = FastAPI()
    app.include_router(k12_router.router, prefix="/api/k12")
    return TestClient(app)


def test_record_list_and_advance_error(client: TestClient):
    created = client.post(
        "/api/k12/errors",
        json={
            "question_id": "q1",
            "question_preview": "368+257",
            "subject": "math",
            "kp_id": "pep-m3-u4-k2",
        },
    )
    assert created.status_code == 200
    assert created.json()["status"] == "pending"

    listed = client.get("/api/k12/errors")
    assert listed.status_code == 200
    assert listed.json()["errors"][0]["question_id"] == "q1"

    advanced = client.post(
        "/api/k12/errors/q1/advance",
        json={"event": "opened_lecture"},
    )
    assert advanced.status_code == 200
    assert advanced.json()["status"] == "reviewing"

    missing = client.post(
        "/api/k12/errors/missing/advance",
        json={"event": "opened_lecture"},
    )
    assert missing.status_code == 404
