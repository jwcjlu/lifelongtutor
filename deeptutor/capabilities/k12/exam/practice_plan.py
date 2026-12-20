"""Persistent K12 practice plans."""

from __future__ import annotations

from dataclasses import asdict, dataclass, field
import json
from pathlib import Path
from typing import Any
import uuid


@dataclass
class PracticePlan:
    plan_id: str
    student_id: str
    title: str
    kind: str
    question_ids: list[str] = field(default_factory=list)
    completed: int = 0
    correct: int = 0

    @property
    def total(self) -> int:
        return len(self.question_ids)

    def to_dict(self) -> dict[str, Any]:
        payload = asdict(self)
        payload["total"] = self.total
        return payload

    @classmethod
    def from_dict(cls, data: dict[str, Any]) -> PracticePlan:
        return cls(
            plan_id=data["plan_id"],
            student_id=data["student_id"],
            title=data.get("title", ""),
            kind=data.get("kind", "knowledge"),
            question_ids=list(data.get("question_ids") or []),
            completed=int(data.get("completed") or 0),
            correct=int(data.get("correct") or 0),
        )


class PracticePlanStore:
    def __init__(self, root: Path) -> None:
        self._root = Path(root)
        self._root.mkdir(parents=True, exist_ok=True)

    def _path(self, student_id: str) -> Path:
        safe = "".join(ch for ch in student_id if ch.isalnum() or ch in {"-", "_"})
        if not safe:
            raise ValueError(f"Invalid student_id: {student_id!r}")
        return self._root / f"{safe}.json"

    def _load_all(self, student_id: str) -> list[PracticePlan]:
        path = self._path(student_id)
        if not path.exists():
            return []
        raw = json.loads(path.read_text(encoding="utf-8"))
        return [PracticePlan.from_dict(item) for item in raw.get("plans") or []]

    def _save_all(self, student_id: str, plans: list[PracticePlan]) -> None:
        payload = {
            "student_id": student_id,
            "plans": [item.to_dict() for item in plans],
        }
        self._path(student_id).write_text(
            json.dumps(payload, ensure_ascii=False, indent=2),
            encoding="utf-8",
        )

    def list_plans(self, student_id: str) -> list[PracticePlan]:
        return self._load_all(student_id)

    def create(
        self,
        *,
        student_id: str,
        title: str,
        kind: str,
        question_ids: list[str],
    ) -> PracticePlan:
        plans = self._load_all(student_id)
        plan = PracticePlan(
            plan_id=f"plan_{uuid.uuid4().hex[:10]}",
            student_id=student_id,
            title=title,
            kind=kind,
            question_ids=list(question_ids),
        )
        plans.insert(0, plan)
        self._save_all(student_id, plans)
        return plan


_STORE: PracticePlanStore | None = None


def get_practice_plan_store() -> PracticePlanStore:
    global _STORE
    if _STORE is None:
        from deeptutor.services.path_service import get_path_service

        root = get_path_service().get_workspace_dir() / "k12" / "plans"
        _STORE = PracticePlanStore(root)
    return _STORE
