"""Persistent per-student vocabulary books."""

from __future__ import annotations

from dataclasses import asdict
import json
from pathlib import Path
from typing import Any
import uuid

from deeptutor.capabilities.k12.language.models import (
    CreateWordEntryInput,
    CreateWordEntryResult,
    PracticeMode,
    PracticeRecord,
    WordEntry,
    WordMemoryStage,
    advance_memory_stage,
)


def _word_to_dict(entry: WordEntry) -> dict[str, Any]:
    payload = asdict(entry)
    payload["memory_stage"] = entry.memory_stage.value
    payload["practice_history"] = [
        {
            **asdict(record),
            "mode": record.mode.value,
        }
        for record in entry.practice_history
    ]
    return payload


def _word_from_dict(data: dict[str, Any]) -> WordEntry:
    history = [
        PracticeRecord(
            mode=PracticeMode(item["mode"]),
            result=item.get("result", ""),
            detail=item.get("detail", ""),
            timestamp=float(item.get("timestamp") or 0.0),
        )
        for item in data.get("practice_history") or []
    ]
    return WordEntry(
        id=data["id"],
        student_id=data["student_id"],
        subject=data["subject"],
        word=data["word"],
        definition=data.get("definition", ""),
        source=data.get("source", "textbook"),
        source_ref=data.get("source_ref", ""),
        textbook_lesson=data.get("textbook_lesson", ""),
        pinyin=data.get("pinyin"),
        strokes=data.get("strokes"),
        radical=data.get("radical"),
        phonetic=data.get("phonetic"),
        part_of_speech=data.get("part_of_speech"),
        example_sentence=data.get("example_sentence", ""),
        image_url=data.get("image_url"),
        memory_stage=WordMemoryStage(data.get("memory_stage") or WordMemoryStage.NEW),
        repetition_state=dict(data.get("repetition_state") or {}),
        next_review_at=float(data.get("next_review_at") or 0.0),
        practice_history=history,
    )


class WordStore:
    def __init__(self, root: Path) -> None:
        self._root = Path(root)
        self._root.mkdir(parents=True, exist_ok=True)

    def _path(self, student_id: str) -> Path:
        safe = "".join(ch for ch in student_id if ch.isalnum() or ch in {"-", "_"})
        if not safe:
            raise ValueError(f"Invalid student_id: {student_id!r}")
        return self._root / f"{safe}.json"

    def list_words(self, student_id: str) -> list[WordEntry]:
        path = self._path(student_id)
        if not path.exists():
            return []
        raw = json.loads(path.read_text(encoding="utf-8"))
        return [_word_from_dict(item) for item in raw.get("words") or []]

    def _save(self, student_id: str, words: list[WordEntry]) -> None:
        payload = {"student_id": student_id, "words": [_word_to_dict(item) for item in words]}
        self._path(student_id).write_text(
            json.dumps(payload, ensure_ascii=False, indent=2),
            encoding="utf-8",
        )

    def add_textbook_words(
        self,
        *,
        student_id: str,
        textbook_id: str,
        lesson: str,
        subject: str,
        words: list[str],
    ) -> CreateWordEntryResult:
        existing_words = self.list_words(student_id)
        by_key = {(item.subject, item.word): item for item in existing_words}
        created: list[str] = []
        already: list[str] = []
        inputs = CreateWordEntryInput.from_textbook_words(
            textbook_id=textbook_id,
            lesson=lesson,
            words=words,
            student_id=student_id,
            subject=subject,
        )
        for item in inputs:
            found = by_key.get((item.subject, item.word))
            if found is not None:
                already.append(found.id)
                continue
            entry = WordEntry(
                id=f"w_{uuid.uuid4().hex[:10]}",
                student_id=student_id,
                subject=subject,
                word=item.word,
                definition=item.definition,
                source="textbook",
                source_ref=textbook_id,
                textbook_lesson=lesson,
            )
            existing_words.append(entry)
            by_key[(subject, item.word)] = entry
            created.append(entry.id)
        self._save(student_id, existing_words)
        return CreateWordEntryResult(
            created=created,
            existing=already,
            total=len(created) + len(already),
        )

    def record_practice(
        self,
        *,
        student_id: str,
        word_id: str,
        mode: PracticeMode,
        result: str,
        detail: str = "",
    ) -> WordEntry:
        words = self.list_words(student_id)
        target = next((item for item in words if item.id == word_id), None)
        if target is None:
            raise KeyError(word_id)
        target.practice_history.append(
            PracticeRecord(mode=mode, result=result, detail=detail)
        )
        target.memory_stage = advance_memory_stage(
            target.memory_stage,
            correct=result == "correct",
        )
        self._save(student_id, words)
        return target


def word_to_dict(entry: WordEntry) -> dict[str, Any]:
    return _word_to_dict(entry)


def get_word_store() -> WordStore:
    from deeptutor.services.path_service import get_path_service

    root = get_path_service().get_workspace_dir() / "k12" / "words"
    return WordStore(root)
