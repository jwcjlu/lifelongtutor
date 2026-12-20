"""K12 teacher persona data models."""

from __future__ import annotations

from dataclasses import dataclass, field
from typing import Literal


Tone = Literal["encouraging", "playful", "calm", "energetic"]
ExplanationStyle = Literal["story_based", "example_driven", "visual", "step_by_step"]
LanguageComplexity = Literal["simple", "moderate"]
Frequency = Literal["high", "moderate", "low"]


@dataclass(frozen=True, slots=True)
class TeacherAvatar:
    avatar_type: Literal["preset", "custom"] = "preset"
    preset_id: str | None = None
    primary_color: str = "#FF6B6B"
    secondary_color: str = "#4ECDC4"


@dataclass(frozen=True, slots=True)
class TeacherVoice:
    provider: str = "azure"
    voice_id: str = "zh-CN-XiaoxiaoNeural"
    speaking_rate: float = 0.9
    pitch: float = 1.0


@dataclass(frozen=True, slots=True)
class TeachingStyle:
    tone: Tone = "encouraging"
    explanation_style: ExplanationStyle = "example_driven"
    language_complexity: LanguageComplexity = "simple"
    use_emoji: bool = True
    praise_frequency: Frequency = "high"
    humor_level: Frequency = "moderate"


@dataclass(frozen=True, slots=True)
class TeacherPersona:
    id: str
    name: str
    is_preset: bool
    style: TeachingStyle = field(default_factory=TeachingStyle)
    voice: TeacherVoice = field(default_factory=TeacherVoice)
    avatar: TeacherAvatar = field(default_factory=TeacherAvatar)
    subjects: list[str] = field(default_factory=list)
    grade_range: tuple[int, int] = (1, 6)
    created_by: str = "system"
    description: str = ""
