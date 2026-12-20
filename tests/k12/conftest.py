"""Isolate K12 tests from the developer's real workspace."""

from __future__ import annotations

from pathlib import Path

import pytest

from deeptutor.capabilities.k12.exam.error_store import ErrorStore
from deeptutor.capabilities.k12.exam.practice_plan import PracticePlanStore
from deeptutor.capabilities.k12.exam.question_bank import QuestionBankStore
from deeptutor.capabilities.k12.language.store import WordStore
from deeptutor.capabilities.k12.lesson.gamification_store import GamificationStore
from deeptutor.capabilities.k12.pet.store import PetStore
from deeptutor.k12.profile import StudentProfileStore


@pytest.fixture(autouse=True)
def isolate_k12_profile_store(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> StudentProfileStore:
    store = StudentProfileStore(tmp_path / "k12-profiles")
    monkeypatch.setattr("deeptutor.k12.profile.get_student_profile_store", lambda: store)
    monkeypatch.setattr("deeptutor.k12.profile.current_student_id", lambda: "local")
    game_store = GamificationStore(tmp_path / "k12-gamification")
    monkeypatch.setattr(
        "deeptutor.capabilities.k12.lesson.gamification.get_gamification_store",
        lambda: game_store,
    )
    monkeypatch.setattr(
        "deeptutor.api.routers.k12.get_gamification_store",
        lambda: game_store,
    )
    monkeypatch.setattr(
        "deeptutor.capabilities.k12.lesson.gamification.current_student_id",
        lambda: "local",
    )
    pet_store = PetStore(tmp_path / "k12-pets")
    monkeypatch.setattr("deeptutor.capabilities.k12.pet.store.get_pet_store", lambda: pet_store)
    monkeypatch.setattr("deeptutor.api.routers.k12.get_pet_store", lambda: pet_store)
    word_store = WordStore(tmp_path / "k12-words")
    monkeypatch.setattr("deeptutor.capabilities.k12.language.store.get_word_store", lambda: word_store)
    monkeypatch.setattr("deeptutor.api.routers.k12.get_word_store", lambda: word_store)
    error_store = ErrorStore(tmp_path / "k12-errors")
    monkeypatch.setattr("deeptutor.capabilities.k12.exam.error_store.get_error_store", lambda: error_store)
    monkeypatch.setattr("deeptutor.api.routers.k12.get_error_store", lambda: error_store)
    question_store = QuestionBankStore(tmp_path / "k12-questions")
    monkeypatch.setattr(
        "deeptutor.capabilities.k12.exam.question_bank.get_question_bank_store",
        lambda: question_store,
    )
    monkeypatch.setattr(
        "deeptutor.api.routers.k12.get_question_bank_store",
        lambda: question_store,
    )
    plan_store = PracticePlanStore(tmp_path / "k12-plans")
    monkeypatch.setattr(
        "deeptutor.capabilities.k12.exam.practice_plan.get_practice_plan_store",
        lambda: plan_store,
    )
    monkeypatch.setattr(
        "deeptutor.api.routers.k12.get_practice_plan_store",
        lambda: plan_store,
    )
    return store
