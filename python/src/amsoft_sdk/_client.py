from os import PathLike
from pathlib import Path
from typing import BinaryIO, cast
from urllib.parse import urljoin

import httpx

from ._types import PronunciationAssessment

_PRONUNCIATION_PATH = "/api/v1/speech/pronunciation-assessment"


class AMSoftError(Exception):
    """An HTTP error returned by the AMSoft API."""

    def __init__(
        self,
        message: str,
        *,
        status: int,
        code: str,
        retry_after: str | None = None,
    ) -> None:
        super().__init__(message)
        self.status = status
        self.code = code
        self.retry_after = retry_after


class _Speech:
    def __init__(self, api_key: str, base_url: str, timeout: float) -> None:
        self._api_key = api_key
        self._endpoint = urljoin(base_url, _PRONUNCIATION_PATH)
        self._timeout = timeout

    def assess_pronunciation(
        self,
        *,
        audio: str | PathLike[str] | bytes,
        reference_text: str,
    ) -> PronunciationAssessment:
        """Score a WAV file or its bytes against the English reference text."""
        if isinstance(audio, bytes):
            return self._assess(audio, reference_text)

        with Path(audio).open("rb") as source:
            return self._assess(source, reference_text)

    def _assess(
        self, audio: BinaryIO | bytes, reference_text: str
    ) -> PronunciationAssessment:
        response = httpx.post(
            self._endpoint,
            headers={"Authorization": f"Bearer {self._api_key}"},
            files={"audio": ("recording.wav", audio, "audio/wav")},
            data={"referenceText": reference_text},
            follow_redirects=False,
            timeout=self._timeout,
        )

        try:
            result = response.json()
        except ValueError:
            result = None

        if not response.is_success:
            error = result.get("error") if isinstance(result, dict) else None
            if not isinstance(error, dict):
                error = {}
            code = error.get("code")
            message = error.get("message")
            raise AMSoftError(
                message if isinstance(message, str)
                else f"AMSoft API returned HTTP {response.status_code}.",
                status=response.status_code,
                code=code if isinstance(code, str) else "http_error",
                retry_after=response.headers.get("Retry-After"),
            )
        if (
            not isinstance(result, dict)
            or type(result.get("score")) is not int
            or not isinstance(result.get("words"), list)
        ):
            raise AMSoftError(
                "AMSoft API returned an invalid assessment.",
                status=response.status_code,
                code="invalid_response",
            )

        return cast(PronunciationAssessment, result)


class AMSoft:
    """Client for the account-authenticated AMSoft API."""

    def __init__(
        self,
        *,
        api_key: str,
        base_url: str = "https://amsoft.vn",
        timeout: float = 60.0,
    ) -> None:
        key = api_key.strip()
        if not key:
            raise ValueError("An AMSoft account API key is required.")
        self.speech = _Speech(key, base_url, timeout)
