const pronunciationPath = "/api/v1/speech/pronunciation-assessment";

export interface Timing {
  startMs?: number;
  durationMs?: number;
}

export interface SyllableScore extends Timing {
  syllable: string;
  grapheme?: string;
  accuracy: number;
}

export interface PhonemeScore extends Timing {
  phoneme: string;
  accuracy: number;
}

export interface WordScore extends Timing {
  word: string;
  accuracy: number | null;
  errorType: string;
  syllables: SyllableScore[];
  phonemes: PhonemeScore[];
}

export interface PronunciationAssessment {
  rubric: string;
  locale: string;
  score: number;
  scores: { accuracy: number; fluency: number; coverage: number };
  words: WordScore[];
  feedback: {
    type: string;
    message: string;
    word?: string;
    startMs?: number;
  }[];
}

export interface PronunciationRequest {
  audio: Blob | Uint8Array;
  referenceText: string;
  signal?: AbortSignal;
}

export interface AMSoftOptions {
  apiKey: string;
  baseUrl?: string;
}

export class AMSoftError extends Error {
  constructor(
    message: string,
    readonly status: number,
    readonly code: string,
    readonly retryAfter: string | null = null,
  ) {
    super(message);
    this.name = "AMSoftError";
  }
}

function jsonObject(value: unknown): Record<string, unknown> | undefined {
  if (typeof value === "object" && value !== null && !Array.isArray(value)) {
    return value as Record<string, unknown>;
  }
}

class Speech {
  readonly #endpoint: URL;
  readonly #apiKey: string;

  constructor(apiKey: string, baseUrl: string) {
    this.#endpoint = new URL(pronunciationPath, baseUrl);
    this.#apiKey = apiKey;
  }

  async assessPronunciation({
    audio,
    referenceText,
    signal,
  }: PronunciationRequest): Promise<PronunciationAssessment> {
    const body = new FormData();
    const pcm = audio instanceof Blob ? audio : new Uint8Array(audio);
    body.set("audio", new Blob([pcm], { type: "audio/wav" }), "recording.wav");
    body.set("referenceText", referenceText);
    const deadline = AbortSignal.timeout(60_000);

    const response = await fetch(this.#endpoint, {
      method: "POST",
      headers: { Authorization: "Bearer " + this.#apiKey },
      redirect: "error",
      body,
      signal: signal ? AbortSignal.any([signal, deadline]) : deadline,
    });

    const result: unknown = await response.json().catch(() => null);
    const data = jsonObject(result);
    if (!response.ok) {
      const error = jsonObject(data?.error);
      throw new AMSoftError(
        typeof error?.message === "string"
          ? error.message
          : "AMSoft API returned HTTP " + response.status + ".",
        response.status,
        typeof error?.code === "string" ? error.code : "http_error",
        response.headers.get("Retry-After"),
      );
    }
    if (typeof data?.score !== "number" || !Array.isArray(data.words)) {
      throw new AMSoftError(
        "AMSoft API returned an invalid assessment.",
        response.status,
        "invalid_response",
      );
    }

    return result as PronunciationAssessment;
  }
}

export class AMSoft {
  readonly speech: Speech;

  constructor({ apiKey, baseUrl = "https://amsoft.vn" }: AMSoftOptions) {
    const key = apiKey.trim();
    if (!key) throw new TypeError("An AMSoft account API key is required.");
    this.speech = new Speech(key, baseUrl);
  }
}
