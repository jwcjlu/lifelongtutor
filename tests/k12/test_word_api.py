"""K12 word-book REST API: list, add textbook words, and record practice."""

from __future__ import annotations

from pathlib import Path

import pytest

pytest.importorskip("fastapi")
from fastapi import FastAPI
from fastapi.testclient import TestClient

from deeptutor.capabilities.k12.language.store import WordStore


@pytest.fixture
def client(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> TestClient:
    from deeptutor.api.routers import k12 as k12_router

    word_store = WordStore(tmp_path / "words")
    monkeypatch.setattr(k12_router, "get_word_store", lambda: word_store)
    monkeypatch.setattr(k12_router, "current_student_id", lambda: "stu-1")

    app = FastAPI()
    app.include_router(k12_router.router, prefix="/api/k12")
    return TestClient(app)


def test_add_and_list_words(client: TestClient):
    created = client.post(
        "/api/k12/words",
        json={
            "textbook_id": "pep-chinese-g3-a",
            "lesson": "第一课",
            "subject": "chinese",
            "words": ["春天", "认真"],
        },
    )
    assert created.status_code == 200
    assert created.json()["total"] == 2

    listed = client.get("/api/k12/words")
    assert listed.status_code == 200
    words = {item["word"] for item in listed.json()["words"]}
    assert words == {"春天", "认真"}


def test_practice_advances_memory_stage(client: TestClient):
    created = client.post(
        "/api/k12/words",
        json={
            "textbook_id": "pep-chinese-g3-a",
            "lesson": "第一课",
            "subject": "chinese",
            "words": ["春天"],
        },
    )
    word_id = created.json()["created"][0]
    practiced = client.post(
        f"/api/k12/words/{word_id}/practice",
        json={"mode": "flashcard", "result": "correct"},
    )
    assert practiced.status_code == 200
    assert practiced.json()["memory_stage"] == "learning"

    missing = client.post(
        "/api/k12/words/missing/practice",
        json={"mode": "flashcard", "result": "correct"},
    )
    assert missing.status_code == 404
