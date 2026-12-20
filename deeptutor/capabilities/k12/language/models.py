"""Language learning models — word entries, SRS memory stages, practice modes,
and listening exercises for Chinese vocabulary and English vocabulary/listening."""

from __future__ import annotations

from dataclasses import dataclass, field
from enum import Enum
import time


# ---- Memory Stages ----

class WordMemoryStage(str, Enum):
    NEW = "new"
    LEARNING = "learning"
    SHORT_TERM = "short_term"
    CONSOLIDATING = "consolidating"
    MASTERED = "mastered"


def advance_memory_stage(current: WordMemoryStage, *, correct: bool) -> WordMemoryStage:
    """Advance or regress a word through the SRS memory stages."""
    if correct:
        transitions = {
            WordMemoryStage.NEW: WordMemoryStage.LEARNING,
            WordMemoryStage.LEARNING: WordMemoryStage.SHORT_TERM,
            WordMemoryStage.SHORT_TERM: WordMemoryStage.CONSOLIDATING,
            WordMemoryStage.CONSOLIDATING: WordMemoryStage.MASTERED,
            WordMemoryStage.MASTERED: WordMemoryStage.MASTERED,
        }
    else:
        transitions = {
            WordMemoryStage.NEW: WordMemoryStage.NEW,
            WordMemoryStage.LEARNING: WordMemoryStage.NEW,
            WordMemoryStage.SHORT_TERM: WordMemoryStage.LEARNING,
            WordMemoryStage.CONSOLIDATING: WordMemoryStage.SHORT_TERM,
            WordMemoryStage.MASTERED: WordMemoryStage.CONSOLIDATING,
        }
    return transitions[current]


# ---- Practice Modes ----

class PracticeMode(str, Enum):
    FLASHCARD = "flashcard"
    DICTATION = "dictation"
    PRONUNCIATION = "pronunciation"
    SPELLING = "spelling"
    USAGE = "usage"


@dataclass
class PracticeRecord:
    """One practice attempt on a word."""
    mode: PracticeMode
    result: str  # "correct" | "partial" | "incorrect"
    detail: str = ""
    timestamp: float = field(default_factory=time.time)


# ---- Word Entry ----

@dataclass
class WordEntry:
    """A Chinese vocabulary item or English word for spaced-repetition learning."""

    id: str
    student_id: str
    subject: str  # "chinese" | "english"
    word: str
    definition: str = ""
    source: str = "textbook"  # "textbook" | "reading" | "exam" | "manual"
    source_ref: str = ""
    textbook_lesson: str = ""

    # Chinese-specific
    pinyin: str | None = None
    strokes: int | None = None
    radical: str | None = None

    # English-specific
    phonetic: str | None = None
    part_of_speech: str | None = None
    example_sentence: str = ""

    # Image for visual memory aid
    image_url: str | None = None

    # SRS memory state
    memory_stage: WordMemoryStage = WordMemoryStage.NEW
    repetition_state: dict = field(default_factory=dict)
    next_review_at: float = field(default_factory=time.time)
    practice_history: list[PracticeRecord] = field(default_factory=list)


# ---- Word Entry Creation ----

@dataclass
class CreateWordEntryInput:
    """Input for creating word entries from various sources."""

    word: str
    subject: str
    source: str
    source_ref: str
    student_id: str
    definition: str = ""
    textbook_lesson: str = ""

    @classmethod
    def from_textbook_words(
        cls,
        *,
        textbook_id: str,
        lesson: str,
        words: list[str],
        student_id: str,
        subject: str,
    ) -> list[CreateWordEntryInput]:
        return [
            cls(
                word=word,
                subject=subject,
                source="textbook",
                source_ref=textbook_id,
                textbook_lesson=lesson,
                student_id=student_id,
            )
            for word in words
        ]

    @classmethod
    def from_exam_errors(
        cls,
        *,
        exam_title: str,
        wrong_words: list[str],
        student_id: str,
        definitions: dict[str, str] | None = None,
    ) -> list[CreateWordEntryInput]:
        defs = definitions or {}
        return [
            cls(
                word=word,
                subject="english",
                source="exam",
                source_ref=exam_title,
                student_id=student_id,
                definition=defs.get(word, ""),
            )
            for word in wrong_words
        ]


@dataclass
class CreateWordEntryResult:
    """Result of creating word entries."""

    created: list[str]  # word IDs
    existing: list[str]  # already-in-database word IDs
    total: int


# ---- Listening Exercises ----

class ListeningExerciseType(str, Enum):
    WORD_DICTATION = "word_dictation"
    SENTENCE_COMPREHENSION = "sentence_comprehension"
    DIALOGUE = "dialogue"
    PASSAGE = "passage"
    SHADOWING = "shadowing"


def listening_level_for_wpm(wpm: int) -> int:
    """Map words-per-minute to a difficulty level (1-5)."""
    if wpm < 70:
        return 1
    if wpm < 85:
        return 2
    if wpm < 100:
        return 3
    if wpm < 120:
        return 4
    return 5


@dataclass
class ListeningExercise:
    """An English listening comprehension exercise, LLM-generated + TTS-synthesized."""

    id: str
    subject: str  # always "english"
    exercise_type: ListeningExerciseType
    title: str
    wpm: int = 85
    transcript: str = ""
    audio_provider: str = "azure"
    voice_id: str = "en-US-JennyNeural"
    level: int = 2
    unit_vocabulary: list[str] = field(default_factory=list)
    unit_grammar: list[str] = field(default_factory=list)
    questions_json: list[dict] = field(default_factory=list)

    def __post_init__(self):
        if not self.level:
            self.level = listening_level_for_wpm(self.wpm)

    @property
    def questions(self) -> list[dict]:
        """Return questions. For WORD_DICTATION, auto-generate from transcript."""
        if self.exercise_type == ListeningExerciseType.WORD_DICTATION and not self.questions_json:
            words = [w.strip() for w in self.transcript.split(",") if w.strip()]
            return [
                {
                    "type": "dictation",
                    "prompt": f"Write the word you hear",
                    "answer": word,
                }
                for word in words
            ]
        return self.questions_json