"""Per-student K12 profile persistence.

Each student has an independent profile: nickname, grade, enrolled textbooks,
and the currently active textbook. Profiles are stored as JSON files so two
students never share enrollment or progress bindings.
"""

from __future__ import annotations

from dataclasses import asdict, dataclass, field
import json
from pathlib import Path
import time
from typing import Any

from deeptutor.k12 import mastery_path_id_for, textbook_modules


@dataclass
class StudentTextbook:
    textbook_id: str
    mastery_path_id: str
    started_at: float = 0.0
    last_studied_at: float = 0.0
    overall_mastery: float = 0.0
    completed_kps: int = 0
    total_kps: int = 0


@dataclass
class StudentProfile:
    user_id: str
    nickname: str
    grade: int
    enrolled_textbooks: list[StudentTextbook] = field(default_factory=list)
    active_textbook_id: str | None = None

    def to_dict(self) -> dict[str, Any]:
        return asdict(self)

    @classmethod
    def from_dict(cls, data: dict[str, Any]) -> StudentProfile:
        textbooks = [
            StudentTextbook(**item) for item in data.get("enrolled_textbooks", [])
        ]
        return cls(
            user_id=data["user_id"],
            nickname=data.get("nickname", ""),
            grade=int(data.get("grade") or 0),
            enrolled_textbooks=textbooks,
            active_textbook_id=data.get("active_textbook_id"),
        )


class StudentProfileStore:
    """JSON-backed profile store rooted at a directory."""

    def __init__(self, root: Path) -> None:
        self._root = Path(root)
        self._root.mkdir(parents=True, exist_ok=True)

    def _path(self, user_id: str) -> Path:
        safe = "".join(ch for ch in user_id if ch.isalnum() or ch in {"-", "_"})
        if not safe:
            raise ValueError(f"Invalid user_id: {user_id!r}")
        return self._root / f"{safe}.json"

    def load(self, user_id: str) -> StudentProfile | None:
        path = self._path(user_id)
        if not path.exists():
            return None
        return StudentProfile.from_dict(json.loads(path.read_text(encoding="utf-8")))

    def save(self, profile: StudentProfile) -> StudentProfile:
        path = self._path(profile.user_id)
        path.write_text(
            json.dumps(profile.to_dict(), ensure_ascii=False, indent=2),
            encoding="utf-8",
        )
        return profile

    def upsert(self, *, user_id: str, nickname: str, grade: int) -> StudentProfile:
        existing = self.load(user_id)
        if existing is None:
            profile = StudentProfile(user_id=user_id, nickname=nickname, grade=grade)
        else:
            existing.nickname = nickname
            existing.grade = grade
            profile = existing
        return self.save(profile)

    def enroll(self, user_id: str, textbook_id: str) -> StudentProfile:
        profile = self.load(user_id)
        if profile is None:
            profile = StudentProfile(user_id=user_id, nickname="", grade=0)
        for item in profile.enrolled_textbooks:
            if item.textbook_id == textbook_id:
                profile.active_textbook_id = textbook_id
                item.last_studied_at = time.time()
                return self.save(profile)

        modules = textbook_modules(textbook_id)
        total_kps = sum(len(mod.knowledge_points) for mod in modules)
        now = time.time()
        profile.enrolled_textbooks.append(
            StudentTextbook(
                textbook_id=textbook_id,
                mastery_path_id=mastery_path_id_for(textbook_id),
                started_at=now,
                last_studied_at=now,
                total_kps=total_kps,
            )
        )
        profile.active_textbook_id = textbook_id
        return self.save(profile)

    def set_active(self, user_id: str, textbook_id: str) -> StudentProfile:
        profile = self.load(user_id)
        if profile is None:
            raise ValueError(f"Unknown student: {user_id}")
        enrolled_ids = {item.textbook_id for item in profile.enrolled_textbooks}
        if textbook_id not in enrolled_ids:
            raise ValueError(f"Student {user_id} is not enrolled in {textbook_id}")
        profile.active_textbook_id = textbook_id
        return self.save(profile)


def current_student_id() -> str:
    from deeptutor.multi_user.context import get_current_user_or_none

    user = get_current_user_or_none()
    if user is None:
        return "local"
    return user.id


def get_student_profile_store() -> StudentProfileStore:
    from deeptutor.services.path_service import get_path_service

    root = get_path_service().get_workspace_dir() / "k12" / "profiles"
    return StudentProfileStore(root)
