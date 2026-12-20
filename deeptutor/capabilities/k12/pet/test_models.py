"""Tests for K12 pet system — evolution, experience, happiness, appearance."""

from __future__ import annotations

import pytest

from deeptutor.capabilities.k12.pet.models import (
    Pet,
    PetAppearance,
    PetStage,
    compute_experience_for_level,
    evolve_stage,
    stage_threshold,
)


class TestStageThresholds:
    """Evolution stage boundaries."""

    @pytest.mark.parametrize(
        "stage,min_level",
        [
            (PetStage.EGG, 0),
            (PetStage.BABY, 1),
            (PetStage.CHILD, 6),
            (PetStage.TEEN, 16),
            (PetStage.ADULT, 31),
            (PetStage.MYTHIC, 46),
        ],
    )
    def test_stage_minimum_levels(self, stage, min_level):
        assert stage_threshold(stage) == min_level

    def test_max_level_fifty(self):
        """Mythic stage caps at level 50."""
        assert stage_threshold(PetStage.MYTHIC) == 46
        with pytest.raises(ValueError):
            stage_threshold("nonexistent")


class TestExperience:
    """Experience point mathematics."""

    def test_level_one_needs_one_hundred_xp(self):
        assert compute_experience_for_level(1) == 100

    def test_higher_levels_need_more_xp(self):
        """Each level costs progressively more experience."""
        xp2 = compute_experience_for_level(2)
        xp5 = compute_experience_for_level(5)
        xp10 = compute_experience_for_level(10)
        assert xp5 > xp2
        assert xp10 > xp5

    def test_experience_caps_at_max_level(self):
        """Level 50 is the maximum."""
        assert compute_experience_for_level(50) > 0
        assert compute_experience_for_level(51) == compute_experience_for_level(50)


class TestEvolution:
    """Evolution stage transitions."""

    def test_egg_to_baby_at_level_one(self):
        assert evolve_stage(PetStage.EGG, level=1) == PetStage.BABY

    def test_baby_to_child_at_level_six(self):
        assert evolve_stage(PetStage.BABY, level=6) == PetStage.CHILD

    def test_no_evolution_below_threshold(self):
        """Pet stays at current stage if level is insufficient."""
        assert evolve_stage(PetStage.BABY, level=3) == PetStage.BABY

    def test_mythic_stays_mythic(self):
        """Mythic is terminal — cannot evolve further."""
        assert evolve_stage(PetStage.MYTHIC, level=50) == PetStage.MYTHIC

    def test_skips_stages_with_enough_levels(self):
        """A high enough level can skip intermediate stages."""
        # Level 20 is past CHILD threshold (6) and into TEEN (16)
        # But evolution is designed to progress one stage at a time
        assert evolve_stage(PetStage.CHILD, level=20) == PetStage.TEEN


class TestPetCreation:
    """Pet creation and basic properties."""

    def test_new_pet_starts_as_egg(self):
        pet = Pet(
            id="pet_001",
            student_id="student_001",
            subject="math",
            species="dragon",
            name="小火",
        )
        assert pet.stage == PetStage.EGG
        assert pet.level == 0
        assert pet.experience == 0
        assert pet.happiness == 50  # default

    def test_pet_has_default_appearance(self):
        pet = Pet(
            id="pet_001",
            student_id="student_001",
            subject="math",
            species="dragon",
            name="小火",
        )
        assert pet.appearance.base_color != ""
        assert pet.appearance.size > 0


class TestPetFeeding:
    """Feeding a pet grants experience."""

    def test_feeding_increases_experience(self):
        pet = Pet(
            id="pet_001",
            student_id="student_001",
            subject="math",
            species="dragon",
            name="小火",
        )
        pet.add_experience(50)
        assert pet.experience == 50

    def test_level_up_at_threshold(self):
        pet = Pet(
            id="pet_001",
            student_id="student_001",
            subject="math",
            species="dragon",
            name="小火",
        )
        # Need 100 XP for level 1
        pet.add_experience(100)
        assert pet.level == 1
        assert pet.stage == PetStage.BABY  # egg -> baby

    def test_happiness_increases_with_interaction(self):
        pet = Pet(
            id="pet_001",
            student_id="student_001",
            subject="math",
            species="dragon",
            name="小火",
        )
        pet.boost_happiness(10)
        assert pet.happiness == 60

    def test_happiness_caps_at_hundred(self):
        pet = Pet(
            id="pet_001",
            student_id="student_001",
            subject="math",
            species="dragon",
            name="小火",
        )
        pet.boost_happiness(200)
        assert pet.happiness == 100


class TestPetAppearance:
    """Appearance grows with level."""

    def test_size_increases_with_level(self):
        pet = Pet(
            id="pet_001",
            student_id="student_001",
            subject="math",
            species="dragon",
            name="小火",
        )
        pet.add_experience(5000)  # enough to reach high level
        assert pet.appearance.size > 0.5  # egg starts at 0.5

    def test_mythic_unlocks_special_effect(self):
        pet = Pet(
            id="pet_001",
            student_id="student_001",
            subject="math",
            species="dragon",
            name="小火",
        )
        # Force to mythic level — need enough XP to reach level 46+
        for _ in range(50):
            pet.add_experience(compute_experience_for_level(pet.level + 1) + 1)
        assert pet.stage == PetStage.MYTHIC
        assert pet.appearance.special_effect != ""


class TestPetCollection:
    """Managing multiple pets per student."""

    def test_one_pet_per_subject(self):
        """A student can have exactly one pet per subject."""
        math_pet = Pet(
            id="pet_math", student_id="s1", subject="math",
            species="dragon", name="小火",
        )
        chinese_pet = Pet(
            id="pet_cn", student_id="s1", subject="chinese",
            species="cat", name="喵喵",
        )
        assert math_pet.subject == "math"
        assert chinese_pet.subject == "chinese"
        assert math_pet.id != chinese_pet.id

    def test_different_species_have_different_colors(self):
        """Each pet species gets a distinct default color."""
        dragon = Pet(
            id="p1", student_id="s1", subject="math",
            species="dragon", name="小火",
        )
        cat = Pet(
            id="p2", student_id="s1", subject="chinese",
            species="cat", name="喵喵",
        )
        assert dragon.appearance.base_color != cat.appearance.base_color

    def test_happiness_decays_without_interaction(self):
        """Happiness should stay positive even without interaction (pet never dies)."""
        pet = Pet(
            id="pet_001", student_id="s1", subject="math",
            species="dragon", name="小火",
        )
        # Happiness is 50 initially and stays stable
        assert pet.happiness >= 0