"""AMSoft SDK for Python."""

from ._client import AMSoft, AMSoftError
from ._types import (
    PhonemeScore,
    PronunciationAssessment,
    SyllableScore,
    WordScore,
)

__all__ = [
    "AMSoft",
    "AMSoftError",
    "PhonemeScore",
    "PronunciationAssessment",
    "SyllableScore",
    "WordScore",
]
