"""Exam diagnosis should persist wrong questions into the K12 error book."""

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


def test_diagnose_records_wrong_questions_into_error_book(client: TestClient):
    diagnosed = client.post(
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
    assert diagnosed.status_code == 200

    listed = client.get("/api/k12/errors")
    assert listed.status_code == 200
    errors = listed.json()["errors"]
    assert len(errors) == 1
    item = errors[0]
    assert item["question_id"] == "q2"
    assert item["student_answer"] == "100"
    assert item["correct_answer"] == "120"
    assert item["kp_id"] == "pep-m3-u1-k2"
    assert item["status"] == "pending"
