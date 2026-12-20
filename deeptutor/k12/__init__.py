"""K12 curriculum data models — textbooks, knowledge points, student profiles.

Extends DeepTutor's existing ``LearningProgress`` and ``KnowledgePoint`` with
grade-level, textbook-version, and student-enrollment metadata.
"""

from __future__ import annotations

from dataclasses import dataclass, field
from pathlib import Path
from typing import Any, Literal

import yaml

from deeptutor.learning.models import KnowledgePoint as BaseKnowledgePoint


def _load_yaml(path: Path) -> dict[str, Any]:
    with open(path, encoding="utf-8") as fh:
        return yaml.safe_load(fh)


_K12_DATA = Path(__file__).resolve().parent


def mastery_path_id_for(textbook_id: str) -> str:
    """Return a LearningStore-safe path id for a textbook.

    LearningStore rejects ``:`` in ids, so the textbook key uses a hyphen.
    """
    return f"k12-{textbook_id}"


@dataclass(frozen=True, slots=True)
class Textbook:
    """One textbook edition (e.g. PEP Math Grade 3 Semester A)."""

    id: str
    name: str
    subject: str
    grade: int
    semester: Literal["上", "下", "全"]
    standard: str
    language: str
    publisher: str
    description: str = ""
    cover_image: str = ""
    recommended_personas: list[str] = field(default_factory=list)
    kb_name: str = ""

    @classmethod
    def load(cls, textbook_id: str) -> Textbook | None:
        path = _K12_DATA / f"curriculum/{textbook_id}.yaml"
        if not path.exists():
            return None
        data = _load_yaml(path)
        return cls(
            id=data["id"],
            name=data["name"],
            subject=data["subject"],
            grade=data["grade"],
            semester=data["semester"],
            standard=data["standard"],
            language=data.get("language", "zh"),
            publisher=data.get("publisher", ""),
            description=data.get("description", ""),
            cover_image=data.get("cover_image", ""),
            recommended_personas=data.get("recommended_personas", []),
            kb_name=data.get("kb_name", ""),
        )


@dataclass(frozen=True, slots=True)
class TextbookModule:
    """One teaching unit within a textbook."""

    id: str
    name: str
    order: int
    source_pages: str = ""
    knowledge_points: list[dict[str, Any]] = field(default_factory=list)


@dataclass(frozen=True, slots=True)
class K12KnowledgePoint:
    """A knowledge point with K12-specific metadata."""

    kp_id: str
    name: str
    type: str  # memory, concept, procedure, design
    difficulty: int = 1  # 1-5 within grade
    estimated_minutes: int = 15
    prerequisite_ids: list[str] = field(default_factory=list)
    canonical_id: str = ""
    quiz_templates: list[str] = field(default_factory=list)


@dataclass
class StudentTextbook:
    """A student's progress on one textbook."""

    textbook_id: str
    mastery_path_id: str
    started_at: float = 0.0
    last_studied_at: float = 0.0
    overall_mastery: float = 0.0
    completed_kps: int = 0
    total_kps: int = 0


_TB_CACHE: dict[str, list[Textbook]] = {}


def list_textbooks(
    subject: str | None = None,
    grade: int | None = None,
) -> list[Textbook]:
    """List available textbooks, optionally filtered by subject and grade."""
    cur_dir = _K12_DATA / "curriculum"
    if not cur_dir.exists():
        return []

    cache_key = f"{subject}|{grade}"
    if cache_key in _TB_CACHE:
        return _TB_CACHE[cache_key]

    textbooks: list[Textbook] = []
    for tb_file in sorted(cur_dir.glob("*.yaml")):
        try:
            data = _load_yaml(tb_file)
        except Exception:
            continue
        if not isinstance(data, dict) or not {"id", "name", "subject", "grade"} <= set(data):
            continue
        tb = Textbook(
            id=data["id"],
            name=data["name"],
            subject=data["subject"],
            grade=data["grade"],
            semester=data.get("semester", "上"),
            standard=data.get("standard", ""),
            language=data.get("language", "zh"),
            publisher=data.get("publisher", ""),
            description=data.get("description", ""),
            cover_image=data.get("cover_image", ""),
            recommended_personas=data.get("recommended_personas", []),
            kb_name=data.get("kb_name", ""),
        )
        if subject and tb.subject != subject:
            continue
        if grade is not None and tb.grade != grade:
            continue
        textbooks.append(tb)

    _TB_CACHE[cache_key] = textbooks
    return textbooks


def textbook_modules(textbook_id: str) -> list[TextbookModule]:
    """Return the module/knowledge-point tree for a textbook."""
    path = _K12_DATA / f"curriculum/{textbook_id}.yaml"
    if not path.exists():
        return []

    data = _load_yaml(path)
    modules: list[TextbookModule] = []
    for mod_data in data.get("modules", []):
        kps = [
            {
                "kp_id": kp["kp_id"],
                "name": kp["name"],
                "type": kp.get("type", "concept"),
                "difficulty": kp.get("difficulty", 1),
                "estimated_minutes": kp.get("estimated_minutes", 15),
                "prerequisite_ids": kp.get("prerequisite_ids", []),
                "canonical_id": kp.get("canonical_id", ""),
                "quiz_templates": kp.get("quiz_templates", []),
            }
            for kp in mod_data.get("knowledge_points", [])
        ]
        modules.append(
            TextbookModule(
                id=mod_data["id"],
                name=mod_data["name"],
                order=mod_data.get("order", len(modules) + 1),
                source_pages=mod_data.get("source_pages", ""),
                knowledge_points=kps,
            )
        )
    return modules


def search_kp(textbook_id: str, query: str) -> list[dict[str, Any]]:
    """Search knowledge points in a textbook by name or description."""
    query_lower = query.lower()
    results = []
    for mod in textbook_modules(textbook_id):
        for kp in mod.knowledge_points:
            if query_lower in kp["name"].lower():
                results.append({**kp, "module_id": mod.id, "module_name": mod.name})
    return results