# skills/edu-socratic/tests/test_board_style.py
import json
from pathlib import Path
from scripts.validate_session import validate_session

FIX = Path(__file__).resolve().parent / "fixtures"
EXAMPLE = Path(__file__).resolve().parents[1] / "examples" / "math-triangle.session.json"


def _load(name):
    return json.loads((FIX / name).read_text(encoding="utf-8"))


def _base():
    return json.loads(EXAMPLE.read_text(encoding="utf-8"))


def test_board_style_accepted():
    assert validate_session(_load("session_with_board_style.json")).ok


def test_board_style_rejects_unknown():
    r = validate_session(_load("session_bad_board_style.json"))
    assert not r.ok
    assert any("board_style" in e for e in r.errors)


def test_meta_unknown_key_rejected():
    data = _base()
    data["meta"] = {"board_style": "chalk", "extra": 1}
    r = validate_session(data)
    assert not r.ok