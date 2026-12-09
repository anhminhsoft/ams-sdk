package vn.amsoft.sdk

import java.io.IOException
import java.net.HttpURLConnection
import java.net.URI
import java.util.UUID
import org.json.JSONException
import org.json.JSONObject

class AMSoft(apiKey: String, baseUrl: String = "https://amsoft.vn") {
    private val key = apiKey.trim()

    init {
        require(key.isNotEmpty()) { "An AMSoft account API key is required." }
    }

    val speech = Speech(
        key,
        URI(baseUrl).resolve("/api/v1/speech/pronunciation-assessment"),
    )
}

class AMSoftError(
    val status: Int,
    val code: String,
    message: String,
    val retryAfter: String? = null,
) : IOException(message)

class Speech internal constructor(
    private val key: String,
    private val endpoint: URI,
) {
    fun assessPronunciation(
        audio: ByteArray,
        referenceText: String,
    ): PronunciationAssessment {
        val boundary = UUID.randomUUID().toString()
        val connection = endpoint.toURL().openConnection() as HttpURLConnection
        connection.requestMethod = "POST"
        connection.instanceFollowRedirects = false
        connection.connectTimeout = 15_000
        connection.readTimeout = 60_000
        connection.doOutput = true
        connection.setRequestProperty("Authorization", "Bearer $key")
        connection.setRequestProperty(
            "Content-Type", "multipart/form-data; boundary=$boundary",
        )

        val reference = "Content-Disposition: form-data; name=\"referenceText\""
        val recording = "Content-Disposition: form-data; name=\"audio\"; " +
            "filename=\"recording.wav\"\r\nContent-Type: audio/wav"
        val opening = (
            "--$boundary\r\n$reference\r\n\r\n$referenceText\r\n" +
                "--$boundary\r\n$recording\r\n\r\n"
        ).toByteArray()
        val closing = "\r\n--$boundary--\r\n".toByteArray()
        connection.setFixedLengthStreamingMode(
            opening.size.toLong() + audio.size + closing.size,
        )

        try {
            connection.outputStream.use { output ->
                output.write(opening)
                output.write(audio)
                output.write(closing)
            }
            val status = connection.responseCode
            if (status !in 200..299) {
                val error = connection.errorStream?.bufferedReader()?.use {
                    parseObject(it.readText())?.optJSONObject("error")
                }
                throw AMSoftError(
                    status,
                    error?.optString("code", "http_error") ?: "http_error",
                    error?.optString("message").orEmpty().ifBlank {
                        "AMSoft API returned HTTP $status."
                    },
                    connection.getHeaderField("Retry-After"),
                )
            }
            val payload = connection.inputStream.bufferedReader().use {
                it.readText()
            }
            try {
                return PronunciationAssessment.decode(JSONObject(payload))
            } catch (_: JSONException) {
                throw AMSoftError(
                    status,
                    "invalid_response",
                    "AMSoft API returned an invalid assessment.",
                )
            }
        } finally {
            connection.disconnect()
        }
    }

    private fun parseObject(text: String): JSONObject? = try {
        JSONObject(text)
    } catch (_: JSONException) {
        null
    }
}
