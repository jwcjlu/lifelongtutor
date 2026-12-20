"""K12 imported question bank persistence and REST API."""

from __future__ import annotations

from pathlib import Path

import pytest

pytest.importorskip("fastapi")
from fastapi import FastAPI
from fastapi.testclient import TestClient


@pytest.fixture
def store(tmp_path: Path):
    from deeptutor.capabilities.k12.exam.question_bank import QuestionBankStore

    return QuestionBankStore(tmp_path / "bank")


def test_manual_question_is_saved(store):
    item = store.add(
        student_id="stu-1",
        question_text="一根绳子长 12 米，剪去 1/3，还剩多少米？",
        correct_answer="8 米",
        tags=["家长导入", "中等"],
        source="manual",
    )
    assert item.question_id
    listed = store.list_questions("stu-1")
    assert listed[0].correct_answer == "8 米"
    assert "家长导入" in listed[0].tags


@pytest.fixture
def client(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> TestClient:
    from deeptutor.api.routers import k12 as k12_router
    from deeptutor.capabilities.k12.exam.question_bank import QuestionBankStore

    bank = QuestionBankStore(tmp_path / "bank")
    monkeypatch.setattr(k12_router, "get_question_bank_store", lambda: bank)
    monkeypatch.setattr(k12_router, "current_student_id", lambda: "stu-1")
    app = FastAPI()
    app.include_router(k12_router.router, prefix="/api/k12")
    return TestClient(app)


def test_question_bank_api_add_and_list(client: TestClient):
    created = client.post(
        "/api/k12/questions",
        json={
            "question_text": "一根绳子长 12 米，剪去 1/3，还剩多少米？",
            "correct_answer": "8 米",
            "tags": ["家长导入", "中等"],
        },
    )
    assert created.status_code == 200
    listed = client.get("/api/k12/questions")
    assert listed.status_code == 200
    items = listed.json()["questions"]
    assert items[0]["question_text"].startswith("一根绳子")
    assert items[0]["correct_answer"] == "8 米"


def test_question_bank_imports_parsed_exam_text(client: TestClient):
    imported = client.post(
        "/api/k12/questions/import",
        json={
            "text": "1. 秒针走一圈是多少秒？\n学生答案：\n正确答案：60\n",
            "tags": ["拍照导入"],
        },
    )
    assert imported.status_code == 200
    assert imported.json()["created"] == 1
    listed = client.get("/api/k12/questions")
    assert listed.json()["questions"][0]["correct_answer"] == "60"
