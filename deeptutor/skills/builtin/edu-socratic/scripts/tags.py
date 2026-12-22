# skills/edu-socratic/scripts/tags.py
DIAGNOSIS_TAGS = frozenset({
    "mastered", "taught", "needs_clarification", "conflict",
    "missed_condition", "wrong_formula", "endpoint_error",
    "unit_error", "idk", "other_misconception",
})

ACTIONS = frozenset({"probe", "hint", "explain", "check", "summarize"})
STATUSES = frozenset({"active", "completed", "capped"})
CHECKPOINT_STATUSES = frozenset({"pending", "active", "mastered", "taught"})
BOARD_STYLES = frozenset({"chalk", "lab", "whiteboard", "notebook"})


def is_valid_tag(tag: str) -> bool:
    return tag in DIAGNOSIS_TAGS