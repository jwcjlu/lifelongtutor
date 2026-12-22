#!/usr/bin/env python3
"""Validate Agent mapping_notes.json before/after writing lesson.json (not a compiler)."""
from __future__ import annotations

import json
import sys
from typing import Any

ALLOWED_STYLES = {"chalk", "lab", "whiteboard", "notebook"}
ALLOWED_CP = {"mastered", "taught", "pending", "active"}


def check_notes(notes: dict[str, Any]) -> tuple[bool, list[str]]:
    errs: list[str] = []
    for key in ("session_id", "board_style", "checkpoint_beats", "meta_style", "intro_from_problem"):
        if key not in notes:
            errs.append(f"missing field: {key}")
    if errs:
        return False, errs
    if notes["board_style"] not in ALLOWED_STYLES:
        errs.append(f"bad board_style: {notes['board_style']}")
    if notes["meta_style"] not in ALLOWED_STYLES:
        errs.append(f"bad meta_style: {notes['meta_style']}")
    if notes["board_style"] != notes["meta_style"]:
        errs.append("board_style and meta_style must match")
    if notes.get("intro_from_problem") is not True:
        errs.append("intro_from_problem must be true")
    beats = notes["checkpoint_beats"]
    if not isinstance(beats, list) or not beats:
        errs.append("checkpoint_beats must be non-empty list")
    else:
        for i, row in enumerate(beats):
            if not isinstance(row, dict):
                errs.append(f"checkpoint_beats[{i}] not object")
                continue
            for k in ("checkpoint_id", "status", "beats"):
                if k not in row:
                    errs.append(f"checkpoint_beats[{i}] missing {k}")
            if row.get("status") not in ALLOWED_CP:
                errs.append(f"checkpoint_beats[{i}] bad status")
            if not isinstance(row.get("beats"), int) or row["beats"] < 1:
                errs.append(f"checkpoint_beats[{i}] beats must be int >= 1")
            # light personalization hint
            if row.get("status") == "mastered" and row.get("beats", 99) > 2:
                errs.append(f"checkpoint_beats[{i}] mastered should be compressed (beats<=2)")
            if row.get("status") == "taught" and row.get("beats", 0) < 2:
                errs.append(f"checkpoint_beats[{i}] taught should be expanded (beats>=2)")
    return (len(errs) == 0), errs


def main(argv: list[str]) -> int:
    if len(argv) != 2:
        print("usage: check_mapping_notes.py <mapping_notes.json>", file=sys.stderr)
        return 2
    path = argv[1]
    with open(path, encoding="utf-8") as f:
        notes = json.load(f)
    ok, errs = check_notes(notes)
    if ok:
        print("OK")
        return 0
    for e in errs:
        print(e, file=sys.stderr)
    return 1


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))