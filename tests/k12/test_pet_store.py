"""K12 pet collection persistence and feeding."""

from __future__ import annotations

from pathlib import Path

import pytest

from deeptutor.capabilities.k12.pet.models import PetStage


@pytest.fixture
def pet_root(tmp_path: Path) -> Path:
    return tmp_path / "pets"


def test_adopt_one_pet_per_subject(pet_root: Path):
    from deeptutor.capabilities.k12.pet.store import PetStore

    store = PetStore(pet_root)
    dragon = store.adopt(student_id="stu-1", subject="math", species="dragon", name="小火")
    cat = store.adopt(student_id="stu-1", subject="chinese", species="cat", name="喵喵")
    assert dragon.subject == "math"
    assert cat.subject == "chinese"
    again = store.adopt(student_id="stu-1", subject="math", species="dragon", name="小火")
    assert again.id == dragon.id
    collection = store.load("stu-1")
    assert set(collection.pets) == {"math", "chinese"}


def test_feed_consumes_food_and_adds_experience(pet_root: Path):
    from deeptutor.capabilities.k12.pet.store import PetStore

    store = PetStore(pet_root)
    store.adopt(student_id="stu-1", subject="math", species="dragon", name="小火")
    store.add_food("stu-1", 2)
    pet = store.feed("stu-1", "math")
    collection = store.load("stu-1")
    assert collection.pet_food == 1
    assert pet.experience > 0 or pet.level >= 1
    assert pet.happiness > 50


def test_feed_without_food_raises(pet_root: Path):
    from deeptutor.capabilities.k12.pet.store import PetStore

    store = PetStore(pet_root)
    store.adopt(student_id="stu-1", subject="math", species="dragon", name="小火")
    with pytest.raises(ValueError, match="food"):
        store.feed("stu-1", "math")


def test_pet_state_persists_across_store_instances(pet_root: Path):
    from deeptutor.capabilities.k12.pet.store import PetStore

    store = PetStore(pet_root)
    store.adopt(student_id="stu-1", subject="math", species="dragon", name="小火")
    store.add_food("stu-1", 1)
    store.feed("stu-1", "math")

    reloaded = PetStore(pet_root).load("stu-1")
    pet = reloaded.pets["math"]
    assert pet.name == "小火"
    assert pet.stage in {PetStage.EGG, PetStage.BABY}
    assert reloaded.pet_food == 0


def test_two_students_have_isolated_pets(pet_root: Path):
    from deeptutor.capabilities.k12.pet.store import PetStore

    store = PetStore(pet_root)
    store.adopt(student_id="stu-1", subject="math", species="dragon", name="小火")
    store.adopt(student_id="stu-2", subject="math", species="rabbit", name="跳跳")
    assert store.load("stu-1").pets["math"].name == "小火"
    assert store.load("stu-2").pets["math"].name == "跳跳"
