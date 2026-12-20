"""K12 error lecture pipeline: subject-styled steps with filled content."""

from __future__ import annotations

from pathlib import Path

import pytest

pytest.importorskip("fastapi")
from fastapi import FastAPI
from fastapi.testclient import TestClient

from deeptutor.capabilities.k12.exam.error_store import ErrorStore


def test_math_lecture_fills_steps_with_student_answers():
    from deeptutor.capabilities.k12.exam.lecture import build_error_lecture

    lecture = build_error_lecture(
        subject="math",
        question_preview="368 + 257 = ?",
        student_answer="615",
        correct_answer="625",
        error_type="calculation_step",
        kp_id="pep-m3-u4-k2",
    )
    assert lecture["subject"] == "math"
    assert lecture["strategy"] == "step_decompose"
    assert lecture["steps"][0]["step_type"] == "error_location"
    assert "615" in lecture["steps"][0]["content"]
    assert "625" in lecture["steps"][0]["content"]
    assert all(step["content"] for step in lecture["steps"])
    assert any(step["step_type"] == "variant_practice" for step in lecture["steps"])


def test_chinese_lecture_uses_context_expand_steps():
    from deeptutor.capabilities.k12.exam.lecture import build_error_lecture

    lecture = build_error_lecture(
        subject="chinese",
        question_preview="这段话的中心句是哪一句？",
        student_answer="第一句",
        correct_answer="最后一句",
        error_type="comprehension_gap",
        kp_id="pep-c3-u1-k1",
    )
    assert lecture["strategy"] == "context_expand"
    assert any(step["step_type"] == "context_expand" for step in lecture["steps"])


@pytest.fixture
def client(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> TestClient:
    from deeptutor.api.routers import k12 as k12_router

    store = ErrorStore(tmp_path / "errors")
    monkeypatch.setattr(k12_router, "get_error_store", lambda: store)
    monkeypatch.setattr(k12_router, "current_student_id", lambda: "stu-1")
    app = FastAPI()
    app.include_router(k12_router.router, prefix="/api/k12")
    return TestClient(app)


def test_lecture_api_returns_steps_and_marks_reviewing(client: TestClient):
    created = client.post(
        "/api/k12/errors",
        json={
            "question_id": "q1",
            "question_preview": "368 + 257 = ?",
            "subject": "math",
            "kp_id": "pep-m3-u4-k2",
            "student_answer": "615",
            "correct_answer": "625",
            "error_type": "calculation_step",
        },
    )
    assert created.status_code == 200
    assert created.json()["student_answer"] == "615"

    lecture = client.post("/api/k12/errors/q1/lecture")
    assert lecture.status_code == 200
    payload = lecture.json()
    assert payload["question_id"] == "q1"
    assert payload["status"] == "reviewing"
    assert payload["lecture"]["steps"][0]["content"]
    assert "615" in payload["lecture"]["steps"][0]["content"]

    missing = client.post("/api/k12/errors/missing/lecture")
    assert missing.status_code == 404
