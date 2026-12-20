"""K12 exam diagnosis REST API."""

from __future__ import annotations

import pytest

pytest.importorskip("fastapi")
from fastapi import FastAPI
from fastapi.testclient import TestClient


@pytest.fixture
def client(monkeypatch: pytest.MonkeyPatch) -> TestClient:
    from deeptutor.api.routers import k12 as k12_router

    monkeypatch.setattr(k12_router, "current_student_id", lambda: "stu-1")
    app = FastAPI()
    app.include_router(k12_router.router, prefix="/api/k12")
    return TestClient(app)


def test_diagnose_exam_returns_report_and_plan(client: TestClient):
    response = client.post(
        "/api/k12/exams/diagnose",
        json={
            "textbook_id": "pep-math-g3-a",
            "exam_title": "三年级数学期中考试",
            "exam_date": "2026-12-15",
            "items": [
                {
                    "question_id": "q1",
                    "question_text": "秒针走一圈是多少秒？",
                    "student_answer": "60",
                    "correct_answer": "60",
                    "kp_hint": "认识秒",
                },
                {
                    "question_id": "q2",
                    "question_text": "2分 = （ ）秒",
                    "student_answer": "100",
                    "correct_answer": "120",
                    "kp_hint": "时间单位的换算",
                },
            ],
        },
    )
    assert response.status_code == 200
    payload = response.json()
    assert payload["report"]["student_score"] == 1
    assert payload["report"]["total_score"] == 2
    assert payload["report"]["critical_kp_count"] == 1
    assert payload["plan"]["immediate_actions"][0]["kp_id"] == "pep-m3-u1-k2"
