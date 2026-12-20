"""K12 practice plans, error tags, and PDF export."""

from __future__ import annotations

import base64
from pathlib import Path

import pytest

pytest.importorskip("fastapi")
from fastapi import FastAPI
from fastapi.testclient import TestClient


@pytest.fixture
def client(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> TestClient:
    from deeptutor.api.routers import k12 as k12_router
    from deeptutor.capabilities.k12.exam.error_store import ErrorStore
    from deeptutor.capabilities.k12.exam.practice_plan import PracticePlanStore

    errors = ErrorStore(tmp_path / "errors")
    plans = PracticePlanStore(tmp_path / "plans")
    monkeypatch.setattr(k12_router, "get_error_store", lambda: errors)
    monkeypatch.setattr(k12_router, "get_practice_plan_store", lambda: plans)
    monkeypatch.setattr(k12_router, "current_student_id", lambda: "stu-1")
    app = FastAPI()
    app.include_router(k12_router.router, prefix="/api/k12")
    return TestClient(app)


def test_create_and_list_practice_plan(client: TestClient):
    created = client.post(
        "/api/k12/plans",
        json={
            "title": "万以内进位加法",
            "kind": "knowledge",
            "question_ids": ["q1", "q2"],
        },
    )
    assert created.status_code == 200
    listed = client.get("/api/k12/plans")
    assert listed.status_code == 200
    plans = listed.json()["plans"]
    assert plans[0]["title"] == "万以内进位加法"
    assert plans[0]["total"] == 2


def test_update_error_tags_and_export_pdf(client: TestClient):
    recorded = client.post(
        "/api/k12/errors",
        json={
            "question_id": "q1",
            "question_preview": "368 + 257 = ?",
            "subject": "math",
            "kp_id": "pep-m3-u2-k1",
            "student_answer": "615",
            "correct_answer": "625",
            "error_type": "calculation",
        },
    )
    assert recorded.status_code == 200
    tagged = client.post(
        "/api/k12/errors/q1/tags",
        json={"tags": ["计算错误", "期中考试"]},
    )
    assert tagged.status_code == 200
    assert tagged.json()["tags"] == ["计算错误", "期中考试"]

    exported = client.post("/api/k12/errors/export-pdf", json={"question_ids": ["q1"]})
    assert exported.status_code == 200
    pdf = base64.b64decode(exported.json()["pdf_base64"])
    assert pdf.startswith(b"%PDF")
