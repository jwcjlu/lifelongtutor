"""Wrong-question lifecycle: pending → reviewing → consolidated → mastered."""

from __future__ import annotations

from pathlib import Path

import pytest


@pytest.fixture
def error_root(tmp_path: Path) -> Path:
    return tmp_path / "errors"


def test_new_error_starts_pending(error_root: Path):
    from deeptutor.capabilities.k12.exam.error_store import ErrorStore

    store = ErrorStore(error_root)
    item = store.record(
        student_id="stu-1",
        question_id="q1",
        question_preview="368+257",
        subject="math",
        kp_id="pep-m3-u4-k2",
    )
    assert item.status == "pending"
    assert item.resolved == 0


def test_open_lecture_moves_to_reviewing(error_root: Path):
    from deeptutor.capabilities.k12.exam.error_store import ErrorStore

    store = ErrorStore(error_root)
    store.record(
        student_id="stu-1",
        question_id="q1",
        question_preview="368+257",
        subject="math",
        kp_id="pep-m3-u4-k2",
    )
    item = store.advance("stu-1", "q1", event="opened_lecture")
    assert item.status == "reviewing"
    assert item.resolved == 1


def test_variant_correct_consolidates_then_two_reviews_master(error_root: Path):
    from deeptutor.capabilities.k12.exam.error_store import ErrorStore

    store = ErrorStore(error_root)
    store.record(
        student_id="stu-1",
        question_id="q1",
        question_preview="368+257",
        subject="math",
        kp_id="pep-m3-u4-k2",
    )
    store.advance("stu-1", "q1", event="opened_lecture")
    consolidated = store.advance("stu-1", "q1", event="variant_correct")
    assert consolidated.status == "consolidated"
    first_review = store.advance("stu-1", "q1", event="review_correct")
    assert first_review.status == "consolidated"
    mastered = store.advance("stu-1", "q1", event="review_correct")
    assert mastered.status == "mastered"
    assert mastered.resolved == 3


def test_review_incorrect_resets_review_count(error_root: Path):
    from deeptutor.capabilities.k12.exam.error_store import ErrorStore

    store = ErrorStore(error_root)
    store.record(
        student_id="stu-1",
        question_id="q1",
        question_preview="368+257",
        subject="math",
        kp_id="pep-m3-u4-k2",
    )
    store.advance("stu-1", "q1", event="opened_lecture")
    store.advance("stu-1", "q1", event="variant_correct")
    store.advance("stu-1", "q1", event="review_correct")
    item = store.advance("stu-1", "q1", event="review_incorrect")
    assert item.status == "consolidated"
    assert item.review_correct_count == 0
