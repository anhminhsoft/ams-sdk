package vn.amsoft.sdk

import org.json.JSONArray
import org.json.JSONObject

data class Scores(val accuracy: Int, val fluency: Int, val coverage: Int)

data class SyllableScore(
    val syllable: String,
    val grapheme: String?,
    val accuracy: Int,
    val startMs: Int?,
    val durationMs: Int?,
)

data class PhonemeScore(
    val phoneme: String,
    val accuracy: Int,
    val startMs: Int?,
    val durationMs: Int?,
)

data class WordScore(
    val word: String,
    val accuracy: Int?,
    val errorType: String,
    val startMs: Int?,
    val durationMs: Int?,
    val syllables: List<SyllableScore>,
    val phonemes: List<PhonemeScore>,
)

data class Feedback(
    val type: String,
    val message: String,
    val word: String?,
    val startMs: Int?,
)

data class PronunciationAssessment(
    val rubric: String,
    val locale: String,
    val score: Int,
    val scores: Scores,
    val words: List<WordScore>,
    val feedback: List<Feedback>,
) {
    internal companion object {
        fun decode(json: JSONObject): PronunciationAssessment {
            val scores = json.getJSONObject("scores")
            return PronunciationAssessment(
                json.getString("rubric"),
                json.getString("locale"),
                json.getInt("score"),
                Scores(
                    scores.getInt("accuracy"),
                    scores.getInt("fluency"),
                    scores.getInt("coverage"),
                ),
                json.getJSONArray("words").objects(::decodeWord),
                json.getJSONArray("feedback").objects {
                    Feedback(
                        it.getString("type"),
                        it.getString("message"),
                        it.optionalString("word"),
                        it.optionalInt("startMs"),
                    )
                },
            )
        }

        private fun decodeWord(json: JSONObject) = WordScore(
            json.getString("word"),
            json.optionalInt("accuracy"),
            json.getString("errorType"),
            json.optionalInt("startMs"),
            json.optionalInt("durationMs"),
            json.getJSONArray("syllables").objects {
                SyllableScore(
                    it.getString("syllable"),
                    it.optionalString("grapheme"),
                    it.getInt("accuracy"),
                    it.optionalInt("startMs"),
                    it.optionalInt("durationMs"),
                )
            },
            json.getJSONArray("phonemes").objects {
                PhonemeScore(
                    it.getString("phoneme"),
                    it.getInt("accuracy"),
                    it.optionalInt("startMs"),
                    it.optionalInt("durationMs"),
                )
            },
        )
    }
}

private fun JSONObject.optionalInt(name: String): Int? =
    if (isNull(name)) null else getInt(name)

private fun JSONObject.optionalString(name: String): String? =
    if (isNull(name)) null else getString(name)

private fun <T> JSONArray.objects(decode: (JSONObject) -> T): List<T> =
    List(length()) { decode(getJSONObject(it)) }
