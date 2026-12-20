"""Persistent K12 gamification state: points, streaks, and badges."""

from __future__ import annotations

from dataclasses import asdict, dataclass, field
from datetime import date, timedelta
import json
from pathlib import Path
from typing import Any

EVENT_POINTS = {
    "quiz_correct": 10,
    "lesson_complete": 50,
    "kp_mastered": 100,
    "streak_milestone": 200,
}


@dataclass
class GamificationState:
    student_id: str
    points: int = 0
    streak_days: int = 0
    last_study_day: str = ""
    badges: list[str] = field(default_factory=list)

    def to_dict(self) -> dict[str, Any]:
        return asdict(self)

    @classmethod
    def from_dict(cls, data: dict[str, Any]) -> GamificationState:
        return cls(
            student_id=data["student_id"],
            points=int(data.get("points") or 0),
            streak_days=int(data.get("streak_days") or 0),
            last_study_day=str(data.get("last_study_day") or ""),
            badges=list(data.get("badges") or []),
        )


class GamificationStore:
    def __init__(self, root: Path) -> None:
        self._root = Path(root)
        self._root.mkdir(parents=True, exist_ok=True)

    def _path(self, student_id: str) -> Path:
        safe = "".join(ch for ch in student_id if ch.isalnum() or ch in {"-", "_"})
        if not safe:
            raise ValueError(f"Invalid student_id: {student_id!r}")
        return self._root / f"{safe}.json"

    def load(self, student_id: str) -> GamificationState:
        path = self._path(student_id)
        if not path.exists():
            return GamificationState(student_id=student_id)
        return GamificationState.from_dict(json.loads(path.read_text(encoding="utf-8")))

    def save(self, state: GamificationState) -> GamificationState:
        path = self._path(state.student_id)
        path.write_text(
            json.dumps(state.to_dict(), ensure_ascii=False, indent=2),
            encoding="utf-8",
        )
        return state

    def award(self, student_id: str, event: str, detail: str = "") -> GamificationState:
        state = self.load(student_id)
        state.points += EVENT_POINTS.get(event, 0)
        if event == "kp_mastered" and "first_mastery" not in state.badges:
            state.badges.append("first_mastery")
        if event == "streak_milestone" and "streak_7" not in state.badges:
            state.badges.append("streak_7")
        return self.save(state)

    def record_study_day(self, student_id: str, day: str | None = None) -> GamificationState:
        today = day or date.today().isoformat()
        state = self.load(student_id)
        if state.last_study_day == today:
            return state
        if state.last_study_day:
            previous = date.fromisoformat(state.last_study_day)
            current = date.fromisoformat(today)
            if current - previous == timedelta(days=1):
                state.streak_days += 1
            else:
                state.streak_days = 1
        else:
            state.streak_days = 1
        state.last_study_day = today
        if state.streak_days >= 7 and "streak_7" not in state.badges:
            state.badges.append("streak_7")
            state.points += EVENT_POINTS["streak_milestone"]
        return self.save(state)


def get_gamification_store() -> GamificationStore:
    from deeptutor.services.path_service import get_path_service

    root = get_path_service().get_workspace_dir() / "k12" / "gamification"
    return GamificationStore(root)
