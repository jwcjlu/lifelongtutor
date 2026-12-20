"""K12 curriculum loader — textbooks, modules, and knowledge-point search."""

from __future__ import annotations

from deeptutor.k12 import Textbook, list_textbooks, search_kp, textbook_modules


def test_load_pep_math_g3_a_metadata():
    textbook = Textbook.load("pep-math-g3-a")
    assert textbook is not None
    assert textbook.id == "pep-math-g3-a"
    assert textbook.name == "人教版数学三年级上册"
    assert textbook.subject == "math"
    assert textbook.grade == 3
    assert textbook.semester == "上"
    assert textbook.publisher == "人民教育出版社"


def test_load_unknown_textbook_returns_none():
    assert Textbook.load("does-not-exist") is None


def test_list_textbooks_filters_by_grade_and_subject():
    math_g3 = list_textbooks(subject="math", grade=3)
    assert any(tb.id == "pep-math-g3-a" for tb in math_g3)
    assert all(tb.subject == "math" and tb.grade == 3 for tb in math_g3)

    chinese = list_textbooks(subject="chinese", grade=3)
    assert all(tb.subject == "chinese" for tb in chinese)
    assert all(tb.id != "pep-math-g3-a" for tb in chinese)


def test_pep_math_g3_a_has_eight_units():
    modules = textbook_modules("pep-math-g3-a")
    assert len(modules) == 8
    assert [mod.order for mod in modules] == list(range(1, 9))
    names = [mod.name for mod in modules]
    assert names[0] == "时、分、秒"
    assert "倍的认识" in names
    assert "多位数乘一位数" in names
    assert "长方形和正方形" in names
    assert "分数的初步认识" in names


def test_knowledge_points_include_quiz_templates_and_canonical_ids():
    modules = textbook_modules("pep-math-g3-a")
    first_kp = modules[0].knowledge_points[0]
    assert first_kp["kp_id"] == "pep-m3-u1-k1"
    assert first_kp["canonical_id"] == "math.grade3.measurement.time_units"
    assert first_kp["quiz_templates"]
    assert "秒" in first_kp["quiz_templates"][0]


def test_search_kp_finds_time_unit_by_name():
    matches = search_kp("pep-math-g3-a", "认识秒")
    assert len(matches) == 1
    assert matches[0]["kp_id"] == "pep-m3-u1-k1"
    assert matches[0]["module_id"] == "pep-m3-u1"


def test_load_pep_chinese_g3_a_and_units():
    textbook = Textbook.load("pep-chinese-g3-a")
    assert textbook is not None
    assert textbook.subject == "chinese"
    assert textbook.grade == 3
    assert textbook.name == "人教版语文三年级上册"
    modules = textbook_modules("pep-chinese-g3-a")
    assert len(modules) >= 4
    assert modules[0].knowledge_points
    listed = list_textbooks(subject="chinese", grade=3)
    assert any(tb.id == "pep-chinese-g3-a" for tb in listed)


def test_load_pep_english_g3_a_and_units():
    textbook = Textbook.load("pep-english-g3-a")
    assert textbook is not None
    assert textbook.subject == "english"
    assert textbook.grade == 3
    assert textbook.name == "人教版英语三年级上册"
    modules = textbook_modules("pep-english-g3-a")
    assert len(modules) >= 4
    assert modules[0].knowledge_points
    listed = list_textbooks(subject="english", grade=3)
    assert any(tb.id == "pep-english-g3-a" for tb in listed)


def test_load_pep_science_g3_a_and_units():
    textbook = Textbook.load("pep-science-g3-a")
    assert textbook is not None
    assert textbook.subject == "science"
    assert textbook.grade == 3
    modules = textbook_modules("pep-science-g3-a")
    assert len(modules) >= 4
    listed = list_textbooks(subject="science", grade=3)
    assert any(tb.id == "pep-science-g3-a" for tb in listed)


def test_prerequisite_ids_refer_to_existing_knowledge_points():
    modules = textbook_modules("pep-math-g3-a")
    known_ids = {kp["kp_id"] for mod in modules for kp in mod.knowledge_points}
    for mod in modules:
        for kp in mod.knowledge_points:
            for prereq in kp["prerequisite_ids"]:
                assert prereq in known_ids, f"{kp['kp_id']} depends on missing {prereq}"
