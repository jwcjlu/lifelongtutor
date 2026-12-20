"""Cross-textbook canonical knowledge-point mapping and archive queries."""

from __future__ import annotations


def test_canonical_map_links_pep_time_conversion():
    from deeptutor.k12.archive import canonical_id_for

    canonical = canonical_id_for("pep-math-g3-a", "pep-m3-u1-k2")
    assert canonical == "math.grade3.measurement.time_conversion"


def test_unknown_kp_has_no_canonical_id():
    from deeptutor.k12.archive import canonical_id_for

    assert canonical_id_for("pep-math-g3-a", "missing-kp") is None


def test_archive_aggregates_mastery_by_canonical_id():
    from deeptutor.k12.archive import LearningArchive

    archive = LearningArchive()
    history = archive.summarize_progress(
        [
            {
                "textbook_id": "pep-math-g3-a",
                "kp_id": "pep-m3-u1-k2",
                "mastery": 0.4,
                "attempts": 3,
            },
            {
                "textbook_id": "bnu-math-g3-a",
                "kp_id": "bnu-m3-u4-k1",
                "mastery": 0.9,
                "attempts": 2,
            },
        ]
    )
    item = history["math.grade3.measurement.time_conversion"]
    assert item["canonical_name"] == "时间单位换算"
    assert item["overall_mastery"] == 0.65
    assert len(item["occurrences"]) == 2


def test_weakness_heatmap_marks_low_mastery_as_critical():
    from deeptutor.k12.archive import LearningArchive

    archive = LearningArchive()
    heatmap = archive.weakness_heatmap(
        [
            {
                "textbook_id": "pep-math-g3-a",
                "kp_id": "pep-m3-u1-k2",
                "mastery": 0.3,
                "attempts": 4,
            }
        ]
    )
    assert heatmap["math.grade3.measurement.time_conversion"] == "critical"
