# skills/edu-socratic/tests/test_tags.py
from scripts.tags import DIAGNOSIS_TAGS, is_valid_tag


def test_required_tags_present():
    assert DIAGNOSIS_TAGS == frozenset({
        "mastered",
        "taught",
        "needs_clarification",
        "conflict",
        "missed_condition",
        "wrong_formula",
        "endpoint_error",
        "unit_error",
        "idk",
        "other_misconception",
    })


def test_unknown_tag_rejected():
    assert is_valid_tag("mastered")
    assert not is_valid_tag("typo_tag")