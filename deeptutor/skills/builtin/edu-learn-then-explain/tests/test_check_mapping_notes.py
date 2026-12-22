from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from scripts.check_mapping_notes import check_notes


def test_valid_notes_pass():
    notes = {
        "session_id": "sess_demo",
        "board_style": "notebook",
        "checkpoint_beats": [
            {"checkpoint_id": "cp_a", "status": "mastered", "beats": 1, "note": "一句带过"},
            {"checkpoint_id": "cp_b", "status": "taught", "beats": 3, "note": "用 explanation_fragments"},
        ],
        "meta_style": "notebook",
        "intro_from_problem": True,
    }
    ok, errs = check_notes(notes)
    assert ok, errs


def test_style_mismatch_fails():
    notes = {
        "session_id": "x",
        "board_style": "notebook",
        "checkpoint_beats": [{"checkpoint_id": "cp_a", "status": "mastered", "beats": 1}],
        "meta_style": "chalk",
        "intro_from_problem": True,
    }
    ok, errs = check_notes(notes)
    assert not ok
    assert any("style" in e.lower() for e in errs)