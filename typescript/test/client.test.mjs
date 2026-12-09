import assert from "node:assert/strict";
import test from "node:test";

import { AMSoft, AMSoftError } from "../dist/index.js";

const response = {
  rubric: "read-aloud-v1",
  locale: "en-US",
  score: 90,
  scores: { accuracy: 93, fluency: 80, coverage: 100 },
  words: [
    {
      word: "good",
      accuracy: 93,
      errorType: "none",
      syllables: [{ syllable: "ɡʊd", accuracy: 93, startMs: 30 }],
      phonemes: [{ phoneme: "ɡ", accuracy: 91, durationMs: 40 }],
    },
  ],
  feedback: [{ type: "practice", message: "Đọc lại ở tốc độ tự nhiên." }],
};

test("assesses a recording with Bearer auth and a multipart WAV", async (t) => {
  const wav = Uint8Array.of(82, 73, 70, 70);
  t.mock.method(globalThis, "fetch", async (url, options) => {
    assert.equal(
      String(url),
      "https://amsoft.vn/api/v1/speech/pronunciation-assessment",
    );
    assert.equal(options.method, "POST");
    assert.equal(options.redirect, "error");
    const headers = new Headers(options.headers);
    assert.equal(headers.get("Authorization"), "Bearer example-key");
    assert.equal(headers.has("Content-Type"), false);
    assert.equal(options.body.get("referenceText"), "Good morning.");
    const file = options.body.get("audio");
    assert.equal(file.type, "audio/wav");
    assert.deepEqual(new Uint8Array(await file.arrayBuffer()), wav);
    return Response.json(response);
  });
  const amsoft = new AMSoft({ apiKey: "example-key" });
  const result = await amsoft.speech.assessPronunciation({
    audio: wav,
    referenceText: "Good morning.",
  });
  assert.deepEqual(result, response);
});

test("exposes HTTP status, error code, and Retry-After", async (t) => {
  const fetch = t.mock.method(globalThis, "fetch", async () =>
    Response.json(
      { error: { code: "speech_quota", message: "Speech quota reached." } },
      { status: 429, headers: { "Retry-After": "9" } },
    ),
  );
  const amsoft = new AMSoft({ apiKey: "example-key" });
  await assert.rejects(
    amsoft.speech.assessPronunciation({
      audio: new Blob(["RIFF"]),
      referenceText: "Good morning.",
    }),
    (error) =>
      error instanceof AMSoftError &&
      error.status === 429 &&
      error.code === "speech_quota" &&
      error.message === "Speech quota reached." &&
      error.retryAfter === "9",
  );
  assert.equal(fetch.mock.callCount(), 1);
});
