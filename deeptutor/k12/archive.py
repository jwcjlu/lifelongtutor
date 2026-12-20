"""Cross-textbook learning archive built on canonical knowledge-point IDs."""

from __future__ import annotations

from collections import defaultdict
from pathlib import Path
from typing import Any

import yaml

from deeptutor.capabilities.k12.exam.diagnosis import classify_weakness_level
from deeptutor.k12 import textbook_modules

_MAP_PATH = Path(__file__).resolve().parent / "curriculum" / "kp_canonical_map.yaml"


def _load_map() -> dict[str, Any]:
    if not _MAP_PATH.exists():
        return {"canonical_kps": []}
    with open(_MAP_PATH, encoding="utf-8") as fh:
        return yaml.safe_load(fh) or {"canonical_kps": []}


def _index() -> tuple[dict[tuple[str, str], str], dict[str, dict[str, Any]]]:
    by_textbook: dict[tuple[str, str], str] = {}
    by_canonical: dict[str, dict[str, Any]] = {}
    for item in _load_map().get("canonical_kps") or []:
        canonical_id = item["id"]
        by_canonical[canonical_id] = item
        for occurrence in item.get("textbook_kps") or []:
            by_textbook[(occurrence["textbook"], occurrence["kp_id"])] = canonical_id
    return by_textbook, by_canonical


def canonical_id_for(textbook_id: str, kp_id: str) -> str | None:
    by_textbook, _ = _index()
    mapped = by_textbook.get((textbook_id, kp_id))
    if mapped:
        return mapped
    for module in textbook_modules(textbook_id):
        for kp in module.knowledge_points:
            if kp["kp_id"] == kp_id:
                return kp.get("canonical_id") or None
    return None


class LearningArchive:
    """Aggregate mastery across textbooks through canonical knowledge-point IDs."""

    def summarize_progress(self, rows: list[dict[str, Any]]) -> dict[str, dict[str, Any]]:
        _, by_canonical = _index()
        grouped: dict[str, list[dict[str, Any]]] = defaultdict(list)
        for row in rows:
            canonical = canonical_id_for(row["textbook_id"], row["kp_id"])
            if not canonical:
                continue
            grouped[canonical].append(row)

        summary: dict[str, dict[str, Any]] = {}
        for canonical, occurrences in grouped.items():
            mastery_values = [float(item.get("mastery") or 0.0) for item in occurrences]
            overall = round(sum(mastery_values) / len(mastery_values), 3)
            meta = by_canonical.get(canonical) or {}
            summary[canonical] = {
                "canonical_id": canonical,
                "canonical_name": meta.get("name") or canonical,
                "overall_mastery": overall,
                "occurrences": occurrences,
            }
        return summary

    def weakness_heatmap(self, rows: list[dict[str, Any]]) -> dict[str, str]:
        summary = self.summarize_progress(rows)
        return {
            canonical: classify_weakness_level(item["overall_mastery"])
            for canonical, item in summary.items()
        }
