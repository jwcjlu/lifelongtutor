import pytest
from scripts.math_check import check_answer, CheckResult

def test_final_answer_equal():
    pytest.importorskip("sympy")
    r = check_answer(expected="2.5", actual="5/2")
    assert r.ok and r.status == "used"

def test_final_answer_not_equal():
    pytest.importorskip("sympy")
    r = check_answer(expected="2.5", actual="3")
    assert not r.ok and r.status == "used"

def test_intermediate_equal():
    pytest.importorskip("sympy")
    r = check_answer(expected="5", actual="sqrt(3**2+4**2)", label="AB")
    assert r.ok and r.status == "used"

def test_intermediate_not_equal():
    pytest.importorskip("sympy")
    r = check_answer(expected="5", actual="6", label="AB")
    assert not r.ok and r.status == "used"

def test_sympy_missing_returns_skipped(monkeypatch):
    import scripts.math_check as mc
    monkeypatch.setattr(mc, "_sympy", None)
    r = check_answer(expected="1", actual="1")
    assert r.status == "skipped"
    assert "sympy" in (r.reason or "").lower()