from typing import NotRequired, TypedDict


class _Timing(TypedDict, total=False):
    startMs: int
    durationMs: int


class SyllableScore(_Timing):
    syllable: str
    grapheme: NotRequired[str]
    accuracy: int


class PhonemeScore(_Timing):
    phoneme: str
    accuracy: int


class WordScore(_Timing):
    word: str
    accuracy: int | None
    errorType: str
    syllables: list[SyllableScore]
    phonemes: list[PhonemeScore]


class _Scores(TypedDict):
    accuracy: int
    fluency: int
    coverage: int


class _Feedback(TypedDict):
    type: str
    message: str
    word: NotRequired[str]
    startMs: NotRequired[int]


class PronunciationAssessment(TypedDict):
    rubric: str
    locale: str
    score: int
    scores: _Scores
    words: list[WordScore]
    feedback: list[_Feedback]
