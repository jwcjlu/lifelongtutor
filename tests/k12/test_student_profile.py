"""Student K12 profile persistence and textbook enrollment isolation."""

from __future__ import annotations

import asyncio
from pathlib import Path

import pytest

from deeptutor.learning.storage import LearningStore


@pytest.fixture
def profile_root(tmp_path: Path) -> Path:
    return tmp_path / "k12"


@pytest.fixture
def learning_store(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> LearningStore:
    store = LearningStore(tmp_path / "learning")
    monkeypatch.setattr("deeptutor.learning.storage.LearningStore", lambda *args, **kwargs: store)
    return store


def test_create_and_load_student_profile(profile_root: Path):
    from deeptutor.k12.profile import StudentProfileStore

    store = StudentProfileStore(profile_root)
    profile = store.upsert(user_id="stu-1", nickname="小明", grade=3)
    loaded = store.load("stu-1")
    assert loaded is not None
    assert loaded.nickname == "小明"
    assert loaded.grade == 3
    assert loaded.enrolled_textbooks == []
    assert loaded.active_textbook_id is None
    assert profile.user_id == "stu-1"


def test_enroll_textbook_records_progress_binding(profile_root: Path):
    from deeptutor.k12.profile import StudentProfileStore

    store = StudentProfileStore(profile_root)
    store.upsert(user_id="stu-1", nickname="小明", grade=3)
    profile = store.enroll("stu-1", "pep-math-g3-a")
    assert profile.active_textbook_id == "pep-math-g3-a"
    assert len(profile.enrolled_textbooks) == 1
    enrolled = profile.enrolled_textbooks[0]
    assert enrolled.textbook_id == "pep-math-g3-a"
    assert enrolled.mastery_path_id == "k12-pep-math-g3-a"
    assert enrolled.total_kps >= 20


def test_enroll_is_idempotent(profile_root: Path):
    from deeptutor.k12.profile import StudentProfileStore

    store = StudentProfileStore(profile_root)
    store.upsert(user_id="stu-1", nickname="小明", grade=3)
    store.enroll("stu-1", "pep-math-g3-a")
    profile = store.enroll("stu-1", "pep-math-g3-a")
    assert len(profile.enrolled_textbooks) == 1


def test_two_students_have_isolated_profiles(profile_root: Path):
    from deeptutor.k12.profile import StudentProfileStore

    store = StudentProfileStore(profile_root)
    store.upsert(user_id="stu-1", nickname="小明", grade=3)
    store.upsert(user_id="stu-2", nickname="小红", grade=4)
    store.enroll("stu-1", "pep-math-g3-a")

    ming = store.load("stu-1")
    hong = store.load("stu-2")
    assert ming is not None and hong is not None
    assert ming.enrolled_textbooks[0].textbook_id == "pep-math-g3-a"
    assert hong.enrolled_textbooks == []
    assert hong.grade == 4


def test_switch_active_textbook_requires_enrollment(profile_root: Path):
    from deeptutor.k12.profile import StudentProfileStore

    store = StudentProfileStore(profile_root)
    store.upsert(user_id="stu-1", nickname="小明", grade=3)
    store.enroll("stu-1", "pep-math-g3-a")
    with pytest.raises(ValueError, match="not enrolled"):
        store.set_active("stu-1", "pep-math-g4-a")
    profile = store.set_active("stu-1", "pep-math-g3-a")
    assert profile.active_textbook_id == "pep-math-g3-a"


def test_enroll_tool_updates_student_profile(
    profile_root: Path,
    learning_store: LearningStore,
    monkeypatch: pytest.MonkeyPatch,
):
    from deeptutor.capabilities.k12.course.tools import K12TextbookEnrollTool
    from deeptutor.k12.profile import StudentProfileStore

    store = StudentProfileStore(profile_root)
    monkeypatch.setattr(
        "deeptutor.k12.profile.get_student_profile_store",
        lambda: store,
    )
    monkeypatch.setattr(
        "deeptutor.k12.profile.current_student_id",
        lambda: "stu-1",
    )
    store.upsert(user_id="stu-1", nickname="小明", grade=3)

    result = asyncio.run(K12TextbookEnrollTool().execute(textbook_id="pep-math-g3-a"))
    assert result.success is not False
    profile = store.load("stu-1")
    assert profile is not None
    assert profile.active_textbook_id == "pep-math-g3-a"
