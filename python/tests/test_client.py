from pathlib import Path
from tempfile import TemporaryDirectory
from unittest import TestCase
from unittest.mock import patch

from amsoft_sdk import AMSoft, AMSoftError

import httpx


class SpeechClientTest(TestCase):
    def test_assesses_a_wav_path_with_bearer_auth(self):
        def post(url, *, headers, files, data, follow_redirects, timeout):
            self.assertEqual(
                url, "https://amsoft.vn/api/v1/speech/pronunciation-assessment"
            )
            self.assertEqual(headers["Authorization"], "Bearer example-key")
            self.assertFalse(follow_redirects)
            self.assertGreater(timeout, 0)
            self.assertEqual(data, {"referenceText": "Good morning."})
            _, audio, media_type = files["audio"]
            self.assertEqual(media_type, "audio/wav")
            self.assertEqual(audio.read(), b"RIFF")
            return httpx.Response(
                200,
                json={
                    "locale": "en-US",
                    "rubric": "read-aloud-v1",
                    "score": 90,
                    "scores": {"accuracy": 93, "fluency": 80, "coverage": 100},
                    "words": [{
                        "word": "good",
                        "accuracy": 93,
                        "errorType": "none",
                        "syllables": [
                            {"syllable": "ɡʊd", "accuracy": 93, "startMs": 30}
                        ],
                        "phonemes": [
                            {"phoneme": "ɡ", "accuracy": 91, "durationMs": 40}
                        ],
                    }],
                    "feedback": [],
                },
            )

        with TemporaryDirectory() as directory:
            audio = Path(directory) / "recording.wav"
            audio.write_bytes(b"RIFF")
            with patch("amsoft_sdk._client.httpx.post", side_effect=post):
                client = AMSoft(api_key="example-key")
                result = client.speech.assess_pronunciation(
                    audio=audio, reference_text="Good morning."
                )

        self.assertEqual(result["score"], 90)
        self.assertEqual(result["words"][0]["syllables"][0]["startMs"], 30)

    def test_exposes_http_status_error_code_and_retry_after(self):
        response = httpx.Response(
            429,
            json={"error": {"code": "speech_quota", "message": "Try again."}},
            headers={"Retry-After": "9"},
        )
        with patch(
            "amsoft_sdk._client.httpx.post", return_value=response
        ) as post:
            with self.assertRaises(AMSoftError) as context:
                AMSoft(api_key="example-key").speech.assess_pronunciation(
                    audio=b"RIFF", reference_text="Good morning."
                )

        self.assertEqual(context.exception.status, 429)
        self.assertEqual(context.exception.code, "speech_quota")
        self.assertEqual(context.exception.retry_after, "9")
        self.assertEqual(str(context.exception), "Try again.")
        post.assert_called_once()
