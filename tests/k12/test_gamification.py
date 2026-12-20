"""K12 gamification persistence: points, streaks, and event awards."""

from __future__ import annotations

import asyncio
from pathlib import Path

import pytest


@pytest.fixture
def game_root(tmp_path: Path) -> Path:
    return tmp_path / "gamification"


def test_new_student_starts_with_zero_points(game_root: Path):
    from deeptutor.capabilities.k12.lesson.gamification_store import GamificationStore

    store = GamificationStore(game_root)
    state = store.load("stu-1")
    assert state.points == 0
    assert state.streak_days == 0
    assert state.badges == []


def test_quiz_correct_awards_points_and_persists(game_root: Path):
    from deeptutor.capabilities.k12.lesson.gamification_store import GamificationStore

    store = GamificationStore(game_root)
    state = store.award("stu-1", "quiz_correct", detail="答对时间换算")
    assert state.points == 10
    reloaded = GamificationStore(game_root).load("stu-1")
    assert reloaded.points == 10


def test_kp_mastered_awards_more_points(game_root: Path):
    from deeptutor.capabilities.k12.lesson.gamification_store import GamificationStore

    store = GamificationStore(game_root)
    store.award("stu-1", "quiz_correct")
    state = store.award("stu-1", "kp_mastered")
    assert state.points == 110


def test_two_students_have_isolated_points(game_root: Path):
    from deeptutor.capabilities.k12.lesson.gamification_store import GamificationStore

    store = GamificationStore(game_root)
    store.award("stu-1", "lesson_complete")
    store.award("stu-2", "quiz_correct")
    assert store.load("stu-1").points == 50
    assert store.load("stu-2").points == 10


def test_daily_lesson_increments_streak(game_root: Path):
    from deeptutor.capabilities.k12.lesson.gamification_store import GamificationStore

    store = GamificationStore(game_root)
    first = store.record_study_day("stu-1", day="2026-12-18")
    second = store.record_study_day("stu-1", day="2026-12-19")
    same = store.record_study_day("stu-1", day="2026-12-19")
    assert first.streak_days == 1
    assert second.streak_days == 2
    assert same.streak_days == 2


def test_broken_streak_resets(game_root: Path):
    from deeptutor.capabilities.k12.lesson.gamification_store import GamificationStore

    store = GamificationStore(game_root)
    store.record_study_day("stu-1", day="2026-12-10")
    state = store.record_study_day("stu-1", day="2026-12-12")
    assert state.streak_days == 1


def test_gamification_tool_persists_award(
    game_root: Path, monkeypatch: pytest.MonkeyPatch
):
    from deeptutor.capabilities.k12.lesson.gamification import K12GamificationTool
    from deeptutor.capabilities.k12.lesson.gamification_store import GamificationStore

    store = GamificationStore(game_root)
    monkeypatch.setattr(
        "deeptutor.capabilities.k12.lesson.gamification.get_gamification_store",
        lambda: store,
    )
    monkeypatch.setattr(
        "deeptutor.capabilities.k12.lesson.gamification.current_student_id",
        lambda: "stu-1",
    )
    result = asyncio.run(K12GamificationTool().execute(event="quiz_correct", detail="答对了"))
    assert result.metadata["points"] == 10
    assert result.metadata["total_points"] == 10
    assert store.load("stu-1").points == 10
