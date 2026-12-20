"""Persistent wrong-question lifecycle for K12 error review."""

from __future__ import annotations

from dataclasses import asdict, dataclass
import json
from pathlib import Path
from typing import Any

_STATUS_RESOLVED = {
    "pending": 0,
    "reviewing": 1,
    "consolidated": 2,
    "mastered": 3,
}


@dataclass
class ErrorRecord:
    student_id: str
    question_id: str
    question_preview: str
    subject: str
    kp_id: str
    student_answer: str = ""
    correct_answer: str = ""
    error_type: str = ""
    status: str = "pending"
    resolved: int = 0
    review_correct_count: int = 0
    tags: list[str] | None = None

    def __post_init__(self) -> None:
        if self.tags is None:
            self.tags = []

    def to_dict(self) -> dict[str, Any]:
        return asdict(self)

    @classmethod
    def from_dict(cls, data: dict[str, Any]) -> ErrorRecord:
        return cls(
            student_id=data["student_id"],
            question_id=data["question_id"],
            question_preview=data.get("question_preview", ""),
            subject=data.get("subject", ""),
            kp_id=data.get("kp_id", ""),
            student_answer=data.get("student_answer", ""),
            correct_answer=data.get("correct_answer", ""),
            error_type=data.get("error_type", ""),
            status=data.get("status", "pending"),
            resolved=int(data.get("resolved") or 0),
            review_correct_count=int(data.get("review_correct_count") or 0),
            tags=list(data.get("tags") or []),
        )


class ErrorStore:
    def __init__(self, root: Path) -> None:
        self._root = Path(root)
        self._root.mkdir(parents=True, exist_ok=True)

    def _path(self, student_id: str) -> Path:
        safe = "".join(ch for ch in student_id if ch.isalnum() or ch in {"-", "_"})
        if not safe:
            raise ValueError(f"Invalid student_id: {student_id!r}")
        return self._root / f"{safe}.json"

    def _load_all(self, student_id: str) -> dict[str, ErrorRecord]:
        path = self._path(student_id)
        if not path.exists():
            return {}
        raw = json.loads(path.read_text(encoding="utf-8"))
        return {
            item["question_id"]: ErrorRecord.from_dict(item)
            for item in raw.get("errors") or []
        }

    def _save_all(self, student_id: str, records: dict[str, ErrorRecord]) -> None:
        payload = {
            "student_id": student_id,
            "errors": [item.to_dict() for item in records.values()],
        }
        self._path(student_id).write_text(
            json.dumps(payload, ensure_ascii=False, indent=2),
            encoding="utf-8",
        )

    def record(
        self,
        *,
        student_id: str,
        question_id: str,
        question_preview: str,
        subject: str,
        kp_id: str,
        student_answer: str = "",
        correct_answer: str = "",
        error_type: str = "",
    ) -> ErrorRecord:
        records = self._load_all(student_id)
        existing = records.get(question_id)
        if existing is not None:
            return existing
        item = ErrorRecord(
            student_id=student_id,
            question_id=question_id,
            question_preview=question_preview,
            subject=subject,
            kp_id=kp_id,
            student_answer=student_answer,
            correct_answer=correct_answer,
            error_type=error_type,
        )
        records[question_id] = item
        self._save_all(student_id, records)
        return item

    def advance(self, student_id: str, question_id: str, *, event: str) -> ErrorRecord:
        records = self._load_all(student_id)
        item = records.get(question_id)
        if item is None:
            raise KeyError(question_id)

        if event == "opened_lecture" and item.status == "pending":
            item.status = "reviewing"
        elif event == "variant_correct" and item.status in {"pending", "reviewing"}:
            item.status = "consolidated"
            item.review_correct_count = 0
        elif event == "review_correct" and item.status == "consolidated":
            item.review_correct_count += 1
            if item.review_correct_count >= 2:
                item.status = "mastered"
        elif event == "review_incorrect" and item.status in {"consolidated", "mastered"}:
            item.status = "consolidated"
            item.review_correct_count = 0

        item.resolved = _STATUS_RESOLVED[item.status]
        records[question_id] = item
        self._save_all(student_id, records)
        return item

    def list_errors(self, student_id: str) -> list[ErrorRecord]:
        return list(self._load_all(student_id).values())

    def get_error(self, student_id: str, question_id: str) -> ErrorRecord:
        item = self._load_all(student_id).get(question_id)
        if item is None:
            raise KeyError(question_id)
        return item

    def set_tags(self, student_id: str, question_id: str, tags: list[str]) -> ErrorRecord:
        records = self._load_all(student_id)
        item = records.get(question_id)
        if item is None:
            raise KeyError(question_id)
        item.tags = list(tags)
        records[question_id] = item
        self._save_all(student_id, records)
        return item


def get_error_store() -> ErrorStore:
    from deeptutor.services.path_service import get_path_service

    root = get_path_service().get_workspace_dir() / "k12" / "errors"
    return ErrorStore(root)
