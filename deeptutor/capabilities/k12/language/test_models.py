"""Tests for language learning subsystem — word entries, SRS memory stages,
practice modes, and listening exercises."""

from __future__ import annotations

import pytest

from deeptutor.capabilities.k12.language.models import (
    CreateWordEntryInput,
    CreateWordEntryResult,
    ListeningExercise,
    ListeningExerciseType,
    PracticeMode,
    PracticeRecord,
    WordEntry,
    WordMemoryStage,
    advance_memory_stage,
    listening_level_for_wpm,
)


class TestWordMemoryStages:
    """SRS memory stage progression for vocabulary."""

    def test_new_word_is_at_new_stage(self):
        word = WordEntry(
            id="w1",
            student_id="s1",
            subject="chinese",
            word="认真",
        )
        assert word.memory_stage == WordMemoryStage.NEW
        assert word.repetition_state == {}
        assert word.practice_history == []

    def test_advance_from_new_to_learning(self):
        assert advance_memory_stage(WordMemoryStage.NEW, correct=True) == WordMemoryStage.LEARNING

    def test_stay_at_new_on_first_failure(self):
        """First practice failure keeps the word at 'new' stage."""
        assert advance_memory_stage(WordMemoryStage.NEW, correct=False) == WordMemoryStage.NEW

    @pytest.mark.parametrize(
        "stage,correct,expected",
        [
            (WordMemoryStage.LEARNING, True, WordMemoryStage.SHORT_TERM),
            (WordMemoryStage.LEARNING, False, WordMemoryStage.NEW),
            (WordMemoryStage.SHORT_TERM, True, WordMemoryStage.CONSOLIDATING),
            (WordMemoryStage.SHORT_TERM, False, WordMemoryStage.LEARNING),
            (WordMemoryStage.CONSOLIDATING, True, WordMemoryStage.MASTERED),
            (WordMemoryStage.CONSOLIDATING, False, WordMemoryStage.SHORT_TERM),
            (WordMemoryStage.MASTERED, True, WordMemoryStage.MASTERED),
            (WordMemoryStage.MASTERED, False, WordMemoryStage.CONSOLIDATING),
        ],
    )
    def test_stage_transitions(self, stage, correct, expected):
        assert advance_memory_stage(stage, correct=correct) == expected


class TestWordEntry:
    """Chinese/English word entries."""

    def test_chinese_word_with_pinyin(self):
        word = WordEntry(
            id="w1",
            student_id="s1",
            subject="chinese",
            word="认真",
            definition="做事专心，不马虎",
            pinyin="rèn zhēn",
            source="textbook",
            source_ref="pep-chinese-g3-a",
            textbook_lesson="第一课",
        )
        assert word.pinyin == "rèn zhēn"
        assert word.phonetic is None
        assert word.strokes is None

    def test_english_word_with_phonetic(self):
        word = WordEntry(
            id="w2",
            student_id="s1",
            subject="english",
            word="example",
            definition="例子，范例",
            phonetic="/ɪgˈzæm.pəl/",
            part_of_speech="noun",
            example_sentence='This is a good example.',
        )
        assert word.phonetic == "/ɪgˈzæm.pəl/"
        assert word.part_of_speech == "noun"
        assert word.pinyin is None

    def test_practice_record_captures_mode_and_result(self):
        word = WordEntry(
            id="w1",
            student_id="s1",
            subject="chinese",
            word="认真",
        )
        record = PracticeRecord(
            mode=PracticeMode.FLASHCARD,
            result="correct",
            detail="记得释义，熟练",
        )
        assert record.mode == PracticeMode.FLASHCARD
        assert record.result == "correct"


class TestCreateWordEntry:
    """Word entry creation from textbook source."""

    def test_create_from_textbook(self):
        entries = CreateWordEntryInput.from_textbook_words(
            textbook_id="pep-chinese-g3-a",
            lesson="第一课",
            words=["春天", "认真", "作业"],
            student_id="s1",
            subject="chinese",
        )
        assert len(entries) == 3
        assert entries[0].word == "春天"
        assert entries[0].source_ref == "pep-chinese-g3-a"
        assert entries[0].textbook_lesson == "第一课"

    def test_create_from_exam_errors(self):
        """Words from exam mistakes get flagged for priority review."""
        entries = CreateWordEntryInput.from_exam_errors(
            exam_title="期中考试",
            wrong_words=["example", "beautiful"],
            student_id="s1",
            definitions={
                "example": "例子",
                "beautiful": "美丽的",
            },
        )
        assert len(entries) == 2
        assert entries[0].source == "exam"
        assert entries[0].source_ref == "期中考试"


class TestListeningExercise:
    """English listening exercises."""

    def test_word_dictation_exercise(self):
        ex = ListeningExercise(
            id="le1",
            subject="english",
            exercise_type=ListeningExerciseType.WORD_DICTATION,
            title="Unit 1 单词听写",
            level=2,
            wpm=80,
            transcript="apple, banana, orange",
            audio_provider="azure",
            voice_id="en-US-JennyNeural",
            unit_vocabulary=["apple", "banana", "orange"],
            unit_grammar=["present simple"],
        )
        assert ex.exercise_type == ListeningExerciseType.WORD_DICTATION
        assert ex.wpm == 80
        assert len(ex.questions) == 3  # one per word

    def test_sentence_comprehension(self):
        ex = ListeningExercise(
            id="le2",
            subject="english",
            exercise_type=ListeningExerciseType.SENTENCE_COMPREHENSION,
            title="Where is Tom?",
            level=1,
            wpm=65,
            transcript="Tom is in the classroom.",
            questions_json=[
                {
                    "type": "choice",
                    "prompt": "Where is Tom?",
                    "options": [
                        {"label": "A", "body": "in the classroom"},
                        {"label": "B", "body": "at home"},
                        {"label": "C", "body": "in the park"},
                    ],
                    "answer": "A",
                }
            ],
        )
        assert len(ex.questions) == 1
        assert ex.questions[0]["prompt"] == "Where is Tom?"

    def test_dialogue_has_multiple_speakers(self):
        ex = ListeningExercise(
            id="le3",
            subject="english",
            exercise_type=ListeningExerciseType.DIALOGUE,
            title="Tom and Lucy",
            level=3,
            wpm=85,
            transcript="Tom: Hi Lucy! Where are you going?\nLucy: I'm going to the library.",
            questions_json=[
                {"type": "choice", "prompt": "Where is Lucy going?", "options": [
                    {"label": "A", "body": "library"},
                    {"label": "B", "body": "school"},
                ], "answer": "A"},
                {"type": "dictation", "prompt": "Write the word you hear", "answer": "library"},
            ],
        )
        assert ex.exercise_type == ListeningExerciseType.DIALOGUE
        assert len(ex.questions) == 2
        assert ex.questions[1]["type"] == "dictation"

    def test_passage_is_longer_content(self):
        ex = ListeningExercise(
            id="le4",
            subject="english",
            exercise_type=ListeningExerciseType.PASSAGE,
            title="My School Day",
            level=4,
            wpm=100,
            transcript=(
                "I get up at 7 o'clock every morning. "
                "After breakfast, I walk to school with my friend Tom. "
                "Our first class is math. I like math very much."
            ),
            questions_json=[
                {"type": "choice", "prompt": "What time does the speaker get up?",
                 "options": [{"label": "A", "body": "7:00"}, {"label": "B", "body": "8:00"}],
                 "answer": "A"},
                {"type": "choice", "prompt": "Who does the speaker walk with?",
                 "options": [{"label": "A", "body": "Tom"}, {"label": "B", "body": "Lucy"}],
                 "answer": "A"},
            ],
        )
        assert ex.level == 4
        assert len(ex.questions) == 2


class TestListeningLevels:
    """WPM-based difficulty levels."""

    @pytest.mark.parametrize(
        "wpm,expected_level",
        [
            (50, 1),
            (65, 1),
            (70, 2),
            (85, 3),
            (100, 4),
            (120, 5),
        ],
    )
    def test_wpm_maps_to_level(self, wpm, expected_level):
        assert listening_level_for_wpm(wpm) == expected_level

    def test_level_auto_set_from_wpm(self):
        ex = ListeningExercise(
            id="le5",
            subject="english",
            exercise_type=ListeningExerciseType.WORD_DICTATION,
            title="测试",
            wpm=75,
            transcript="test content",
        )
        # wpm=75 maps to level 2
        assert ex.level == 2