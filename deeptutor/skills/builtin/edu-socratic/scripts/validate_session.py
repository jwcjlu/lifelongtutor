"""Hand-written Socratic session protocol validator (stdlib only).

CLI: python scripts/validate_session.py path/to/session.json
Exit 0 + "OK" on success; exit 1 + one error per line otherwise.
"""
from __future__ import annotations

import json
import sys
from dataclasses import dataclass, field
from pathlib import Path

try:
    from scripts.tags import (
        ACTIONS, BOARD_STYLES, CHECKPOINT_STATUSES, DIAGNOSIS_TAGS, STATUSES,
        is_valid_tag,
    )
except ImportError:  # run as a plain script
    # On Windows a namespace package named ``scripts`` (e.g. pywin32's
    # site-packages/win32/scripts) can be cached by the failed import above;
    # drop it so this skill's own package resolves from the skill directory.
    sys.modules.pop("scripts", None)
    sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
    from scripts.tags import (  # type: ignore
        ACTIONS, BOARD_STYLES, CHECKPOINT_STATUSES, DIAGNOSIS_TAGS, STATUSES,
        is_valid_tag,
    )

REQUIRED_TOP = ("id", "subject", "status", "checkpoints", "diagnosis", "turns", "validators")
DEFAULT_MAX_TURNS = 12
DONE_STATUSES = {"mastered", "taught"}


@dataclass
class ValidationResult:
    ok: bool
    errors: list[str] = field(default_factory=list)


def _check_tag(tag, where: str, errors: list[str]) -> None:
    if not isinstance(tag, str) or not is_valid_tag(tag):
        errors.append(f"{where}: illegal diagnosis tag {tag!r}")


def _check_figure(fig, where: str, errors: list[str]) -> None:
    """Soft shape check: figure must be useful (caption and/or elements and/or highlight)."""
    if fig is None:
        return
    if not isinstance(fig, dict):
        errors.append(f"{where}: figure must be an object")
        return
    caption = fig.get("caption")
    elements = fig.get("elements")
    highlight = fig.get("highlight")
    has_caption = isinstance(caption, str) and bool(caption.strip())
    has_elements = isinstance(elements, list) and len(elements) > 0
    has_highlight = isinstance(highlight, list) and len(highlight) > 0
    if not (has_caption or has_elements or has_highlight):
        errors.append(
            f"{where}: figure needs caption and/or non-empty elements/highlight"
        )
    if elements is not None:
        if not isinstance(elements, list):
            errors.append(f"{where}: figure.elements must be an array")
        else:
            for j, el in enumerate(elements):
                if not isinstance(el, dict) or not isinstance(el.get("type"), str) or not el.get("type"):
                    errors.append(f"{where}.elements[{j}]: must be object with non-empty type")
    if highlight is not None and not isinstance(highlight, list):
        errors.append(f"{where}: figure.highlight must be an array")


def validate_session(data: dict) -> ValidationResult:
    errors: list[str] = []
    if not isinstance(data, dict):
        return ValidationResult(False, ["session must be an object"])

    for key in REQUIRED_TOP:
        if key not in data:
            errors.append(f"missing required field: {key}")

    status = data.get("status")
    if "status" in data and status not in STATUSES:
        errors.append(f"illegal session status: {status!r}")

    if "meta" in data:
        meta = data.get("meta")
        if not isinstance(meta, dict):
            errors.append("meta must be an object")
        else:
            allowed_meta_keys = frozenset({"board_style"})
            for key in meta:
                if key not in allowed_meta_keys:
                    errors.append(f"meta: unknown key {key!r}")
            bs = meta.get("board_style")
            if bs is not None and bs not in BOARD_STYLES:
                errors.append(f"illegal meta.board_style: {bs!r}")

    problem = data.get("problem")
    if isinstance(problem, dict) and "figure" in problem:
        _check_figure(problem.get("figure"), "problem.figure", errors)

    max_turns = data.get("max_turns", DEFAULT_MAX_TURNS)
    if not isinstance(max_turns, int) or isinstance(max_turns, bool) or max_turns < 1:
        errors.append(f"invalid max_turns: {max_turns!r}")
        max_turns = DEFAULT_MAX_TURNS

    problem = data.get("problem")
    if problem is not None:
        if not isinstance(problem, dict):
            errors.append("problem must be an object")
        else:
            for k in ("text", "answer"):
                if not problem.get(k):
                    errors.append(f"missing required field: problem.{k}")

    # checkpoints
    checkpoints = data.get("checkpoints")
    cps = checkpoints if isinstance(checkpoints, list) else []
    if "checkpoints" in data and not isinstance(checkpoints, list):
        errors.append("checkpoints must be an array")
    for i, cp in enumerate(cps):
        if not isinstance(cp, dict):
            errors.append(f"checkpoints[{i}] must be an object")
            continue
        if not cp.get("id"):
            errors.append(f"checkpoints[{i}]: missing required field: id")
        if cp.get("status") not in CHECKPOINT_STATUSES:
            errors.append(f"checkpoints[{i}]: illegal checkpoint status {cp.get('status')!r}")

    # diagnosis
    diag = data.get("diagnosis")
    if isinstance(diag, dict):
        for tag in diag.get("active") or []:
            _check_tag(tag, "diagnosis.active", errors)
        for j, h in enumerate(diag.get("history") or []):
            for tag in (h.get("tags") or []) if isinstance(h, dict) else []:
                _check_tag(tag, f"diagnosis.history[{j}]", errors)
    elif "diagnosis" in data:
        errors.append("diagnosis must be an object")

    # turns
    turns = data.get("turns")
    tl = turns if isinstance(turns, list) else []
    if "turns" in data and not isinstance(turns, list):
        errors.append("turns must be an array")
    cp_ids = {cp.get("id") for cp in cps if isinstance(cp, dict)}

    prev_clarify = False
    for i, t in enumerate(tl):
        w = f"turns[{i}]"
        if not isinstance(t, dict):
            errors.append(f"{w} must be an object")
            prev_clarify = False
            continue
        action = t.get("action")
        if action is None:
            errors.append(f"{w}: missing required field: action")
        elif action not in ACTIONS:
            errors.append(f"{w}: illegal action {action!r}")
        if not isinstance(t.get("prompt"), str) or not t.get("prompt"):
            errors.append(f"{w}: missing required field: prompt")

        if "figure" in t:
            _check_figure(t.get("figure"), f"{w}.figure", errors)
        teaching = t.get("teaching")
        if isinstance(teaching, dict) and "figure" in teaching:
            _check_figure(teaching.get("figure"), f"{w}.teaching.figure", errors)

        for c in t.get("choices") or []:
            mid = c.get("misconception_id") if isinstance(c, dict) else None
            if mid is not None:
                _check_tag(mid, f"{w}.choices.misconception_id", errors)

        updates = t.get("checkpoint_updates") or []
        for u in updates:
            if not isinstance(u, dict):
                errors.append(f"{w}: checkpoint_updates item must be an object")
                continue
            if u.get("status") not in CHECKPOINT_STATUSES:
                errors.append(f"{w}: illegal checkpoint status {u.get('status')!r}")
            if cp_ids and u.get("id") not in cp_ids:
                errors.append(f"{w}: checkpoint_updates references unknown checkpoint {u.get('id')!r}")

        if prev_clarify:
            if action != "probe":
                errors.append(f"{w}: turn after needs_clarification must be action=probe")
            if updates:
                errors.append(f"{w}: clarification probe must not change checkpoint status")

        delta = t.get("diagnosis_delta")
        prev_clarify = False
        if isinstance(delta, dict):
            tags = delta.get("tags") or []
            for tag in tags:
                _check_tag(tag, f"{w}.diagnosis_delta", errors)
            if "other_misconception" in tags and not str(delta.get("note") or "").strip():
                errors.append(f"{w}: other_misconception requires non-empty note")
            prev_clarify = "needs_clarification" in tags
        elif delta is not None:
            errors.append(f"{w}: diagnosis_delta must be an object")

    outcome = data.get("outcome")
    if isinstance(outcome, dict):
        for fi, frag in enumerate(outcome.get("explanation_fragments") or []):
            if isinstance(frag, dict) and "figure" in frag:
                _check_figure(
                    frag.get("figure"),
                    f"outcome.explanation_fragments[{fi}].figure",
                    errors,
                )

    # status invariants
    if status == "completed":
        for cp in cps:
            if isinstance(cp, dict) and cp.get("status") not in DONE_STATUSES:
                errors.append(f"completed session has unfinished checkpoint {cp.get('id')!r}")
        if not isinstance(outcome, dict) or outcome.get("final_correct") is not True:
            errors.append("completed session requires outcome.final_correct == true")
    elif status == "capped":
        last = tl[-1] if tl and isinstance(tl[-1], dict) else {}
        if not (len(tl) >= max_turns or last.get("action") == "summarize"):
            errors.append("capped session requires len(turns) >= max_turns or last action summarize")
    elif status == "active":
        if len(tl) > max_turns:
            errors.append(f"active session exceeds max_turns ({len(tl)} > {max_turns})")

    return ValidationResult(not errors, errors)


def main(argv: list[str]) -> int:
    if len(argv) != 2:
        print("usage: validate_session.py path/to/session.json", file=sys.stderr)
        return 2
    try:
        data = json.loads(Path(argv[1]).read_text(encoding="utf-8"))
    except (OSError, ValueError) as e:
        print(f"cannot read session: {e}")
        return 1
    r = validate_session(data)
    if r.ok:
        print("OK")
        return 0
    for e in r.errors:
        print(e)
    return 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
