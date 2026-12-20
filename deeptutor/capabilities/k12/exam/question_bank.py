"""Persistent imported question bank for K12 practice."""

from __future__ import annotations

from dataclasses import asdict, dataclass, field
import json
from pathlib import Path
from typing import Any
import uuid


@dataclass
class BankQuestion:
    question_id: str
    student_id: str
    question_text: str
    correct_answer: str
    tags: list[str] = field(default_factory=list)
    source: str = "manual"

    def to_dict(self) -> dict[str, Any]:
        return asdict(self)

    @classmethod
    def from_dict(cls, data: dict[str, Any]) -> BankQuestion:
        return cls(
            question_id=data["question_id"],
            student_id=data["student_id"],
            question_text=data.get("question_text", ""),
            correct_answer=data.get("correct_answer", ""),
            tags=list(data.get("tags") or []),
            source=data.get("source", "manual"),
        )


class QuestionBankStore:
    def __init__(self, root: Path) -> None:
        self._root = Path(root)
        self._root.mkdir(parents=True, exist_ok=True)

    def _path(self, student_id: str) -> Path:
        safe = "".join(ch for ch in student_id if ch.isalnum() or ch in {"-", "_"})
        if not safe:
            raise ValueError(f"Invalid student_id: {student_id!r}")
        return self._root / f"{safe}.json"

    def _load_all(self, student_id: str) -> list[BankQuestion]:
        path = self._path(student_id)
        if not path.exists():
            return []
        raw = json.loads(path.read_text(encoding="utf-8"))
        return [BankQuestion.from_dict(item) for item in raw.get("questions") or []]

    def _save_all(self, student_id: str, items: list[BankQuestion]) -> None:
        payload = {
            "student_id": student_id,
            "questions": [item.to_dict() for item in items],
        }
        self._path(student_id).write_text(
            json.dumps(payload, ensure_ascii=False, indent=2),
            encoding="utf-8",
        )

    def list_questions(self, student_id: str) -> list[BankQuestion]:
        return self._load_all(student_id)

    def add(
        self,
        *,
        student_id: str,
        question_text: str,
        correct_answer: str,
        tags: list[str] | None = None,
        source: str = "manual",
    ) -> BankQuestion:
        items = self._load_all(student_id)
        item = BankQuestion(
            question_id=f"qb_{uuid.uuid4().hex[:10]}",
            student_id=student_id,
            question_text=question_text,
            correct_answer=correct_answer,
            tags=list(tags or []),
            source=source,
        )
        items.insert(0, item)
        self._save_all(student_id, items)
        return item


_STORE: QuestionBankStore | None = None


def get_question_bank_store() -> QuestionBankStore:
    global _STORE
    if _STORE is None:
        from deeptutor.services.path_service import get_path_service

        root = get_path_service().get_workspace_dir() / "k12" / "questions"
        _STORE = QuestionBankStore(root)
    return _STORE
