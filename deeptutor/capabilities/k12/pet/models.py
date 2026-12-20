"""K12 pet system — evolution, experience, happiness, and appearance.

Pets are the core gamification mechanic: each subject has one pet that
grows as the student masters knowledge points.
"""

from __future__ import annotations

from dataclasses import dataclass, field
from enum import Enum
import time


class PetStage(str, Enum):
    EGG = "egg"
    BABY = "baby"
    CHILD = "child"
    TEEN = "teen"
    ADULT = "adult"
    MYTHIC = "mythic"


STAGE_ORDER = [
    PetStage.EGG,
    PetStage.BABY,
    PetStage.CHILD,
    PetStage.TEEN,
    PetStage.ADULT,
    PetStage.MYTHIC,
]

STAGE_LEVELS = {
    PetStage.EGG: 0,
    PetStage.BABY: 1,
    PetStage.CHILD: 6,
    PetStage.TEEN: 16,
    PetStage.ADULT: 31,
    PetStage.MYTHIC: 46,
}

SPECIES_BASE_COLORS = {
    "dragon": "#FF6B6B",
    "cat": "#FFB347",
    "parrot": "#4ECDC4",
    "rabbit": "#FFD700",
    "robot": "#7B68EE",
}


def stage_threshold(stage: PetStage | str) -> int:
    """Minimum level required for a stage."""
    if isinstance(stage, str):
        try:
            stage = PetStage(stage)
        except ValueError:
            raise ValueError(f"Unknown stage: {stage}")
    return STAGE_LEVELS[stage]


def compute_experience_for_level(level: int) -> int:
    """Total experience points needed to reach a level.

    Uses a quadratic curve: XP = 100 * level^1.3
    Caps at level 50.
    """
    if level <= 0:
        return 0
    level = min(level, 50)
    return int(100 * (level ** 1.3))


def evolve_stage(current: PetStage, *, level: int) -> PetStage:
    """Determine the stage for a given level, evolving one step at a time."""
    target_index = 0
    for i, stage in enumerate(STAGE_ORDER):
        if level >= STAGE_LEVELS[stage]:
            target_index = i
        else:
            break
    current_index = STAGE_ORDER.index(current)
    # Evolve at most one stage per check
    if current_index < target_index:
        return STAGE_ORDER[current_index + 1]
    return current


def threshold_for_level(level: int) -> PetStage:
    """Return the expected stage for a given level (no evolution gating)."""
    result = PetStage.EGG
    for stage in STAGE_ORDER:
        if level >= STAGE_LEVELS[stage]:
            result = stage
        else:
            break
    return result


@dataclass
class PetAppearance:
    """Visual properties of a pet."""

    base_color: str = "#FF6B6B"
    pattern: str = "solid"
    accessory: str = ""
    size: float = 0.5
    idle_animation: str = "bounce"
    special_effect: str = ""


@dataclass
class Pet:
    """A student's learning companion pet."""

    id: str
    student_id: str
    subject: str
    species: str
    name: str
    level: int = 0
    experience: int = 0
    stage: PetStage = PetStage.EGG
    appearance: PetAppearance = field(default_factory=PetAppearance)
    happiness: int = 50
    fed_at: float = field(default_factory=time.time)
    evolved_at: dict[str, float] = field(default_factory=dict)
    unlocked_skins: list[str] = field(default_factory=list)

    def __post_init__(self):
        if self.appearance.base_color == "":
            self.appearance.base_color = SPECIES_BASE_COLORS.get(
                self.species, "#FF6B6B"
            )
        if self.appearance.size <= 0:
            self.appearance.size = 0.5

    def add_experience(self, amount: int) -> None:
        """Add experience points, triggering level-ups and evolution."""
        self.experience += amount
        while True:
            xp_needed = compute_experience_for_level(self.level + 1)
            if self.experience >= xp_needed and self.level < 50:
                self.experience -= xp_needed
                self.level += 1
                new_stage = evolve_stage(self.stage, level=self.level)
                if new_stage != self.stage:
                    self.evolved_at[self.stage.value] = time.time()
                    self.stage = new_stage
                self._update_appearance()
            else:
                break

    def boost_happiness(self, amount: int) -> None:
        """Increase happiness, capped at 100."""
        self.happiness = min(100, self.happiness + amount)

    def _update_appearance(self) -> None:
        """Update visual properties based on current level."""
        self.appearance.size = 0.5 + (self.level / 50) * 0.5
        if self.stage == PetStage.MYTHIC and not self.appearance.special_effect:
            self.appearance.special_effect = "glow"