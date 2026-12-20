"""Language word-book persistence and practice progression."""

from __future__ import annotations

from pathlib import Path

import pytest

from deeptutor.capabilities.k12.language.models import PracticeMode, WordMemoryStage


@pytest.fixture
def word_root(tmp_path: Path) -> Path:
    return tmp_path / "words"


def test_add_textbook_words(word_root: Path):
    from deeptutor.capabilities.k12.language.store import WordStore

    store = WordStore(word_root)
    created = store.add_textbook_words(
        student_id="stu-1",
        textbook_id="pep-chinese-g3-a",
        lesson="第一课",
        subject="chinese",
        words=["春天", "认真"],
    )
    assert created.total == 2
    assert len(created.created) == 2
    words = store.list_words("stu-1")
    assert {item.word for item in words} == {"春天", "认真"}
    assert all(item.memory_stage == WordMemoryStage.NEW for item in words)


def test_adding_same_word_is_idempotent(word_root: Path):
    from deeptutor.capabilities.k12.language.store import WordStore

    store = WordStore(word_root)
    store.add_textbook_words(
        student_id="stu-1",
        textbook_id="pep-chinese-g3-a",
        lesson="第一课",
        subject="chinese",
        words=["春天"],
    )
    again = store.add_textbook_words(
        student_id="stu-1",
        textbook_id="pep-chinese-g3-a",
        lesson="第一课",
        subject="chinese",
        words=["春天"],
    )
    assert again.created == []
    assert len(again.existing) == 1
    assert len(store.list_words("stu-1")) == 1


def test_correct_practice_advances_memory_stage(word_root: Path):
    from deeptutor.capabilities.k12.language.store import WordStore

    store = WordStore(word_root)
    created = store.add_textbook_words(
        student_id="stu-1",
        textbook_id="pep-english-g3-a",
        lesson="Unit 1",
        subject="english",
        words=["example"],
    )
    word_id = created.created[0]
    updated = store.record_practice(
        student_id="stu-1",
        word_id=word_id,
        mode=PracticeMode.FLASHCARD,
        result="correct",
    )
    assert updated.memory_stage == WordMemoryStage.LEARNING
    assert len(updated.practice_history) == 1


def test_incorrect_practice_regresses_stage(word_root: Path):
    from deeptutor.capabilities.k12.language.store import WordStore

    store = WordStore(word_root)
    created = store.add_textbook_words(
        student_id="stu-1",
        textbook_id="pep-english-g3-a",
        lesson="Unit 1",
        subject="english",
        words=["example"],
    )
    word_id = created.created[0]
    store.record_practice(
        student_id="stu-1",
        word_id=word_id,
        mode=PracticeMode.FLASHCARD,
        result="correct",
    )
    updated = store.record_practice(
        student_id="stu-1",
        word_id=word_id,
        mode=PracticeMode.SPELLING,
        result="incorrect",
    )
    assert updated.memory_stage == WordMemoryStage.NEW


def test_word_books_are_isolated_per_student(word_root: Path):
    from deeptutor.capabilities.k12.language.store import WordStore

    store = WordStore(word_root)
    store.add_textbook_words(
        student_id="stu-1",
        textbook_id="pep-chinese-g3-a",
        lesson="第一课",
        subject="chinese",
        words=["春天"],
    )
    store.add_textbook_words(
        student_id="stu-2",
        textbook_id="pep-chinese-g3-a",
        lesson="第一课",
        subject="chinese",
        words=["认真"],
    )
    assert [item.word for item in store.list_words("stu-1")] == ["春天"]
    assert [item.word for item in store.list_words("stu-2")] == ["认真"]
