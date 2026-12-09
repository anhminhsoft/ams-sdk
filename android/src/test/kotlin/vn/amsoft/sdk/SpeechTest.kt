package vn.amsoft.sdk

import com.sun.net.httpserver.HttpServer
import java.net.InetSocketAddress
import kotlin.test.Test
import kotlin.test.assertContains
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith

class SpeechTest {
    @Test
    fun retainsHttpErrorAndRetryAfter() {
        val server = HttpServer.create(InetSocketAddress("127.0.0.1", 0), 0)
        val path = "/api/v1/speech/pronunciation-assessment"
        server.createContext(path) { call ->
            assertEquals("POST", call.requestMethod)
            assertEquals(
                "Bearer example-key",
                call.requestHeaders["Authorization"]?.first(),
            )
            val multipart = call.requestBody.bufferedReader().use {
                it.readText()
            }
            assertContains(multipart, "name=\"referenceText\"")
            assertContains(multipart, "Good morning.")
            assertContains(multipart, "Content-Type: audio/wav")
            val error =
                """{"error":{"code":"speech_quota","message":"Try again."}}"""
            val payload = error.toByteArray()
            call.responseHeaders.add("Retry-After", "9")
            call.sendResponseHeaders(429, payload.size.toLong())
            call.responseBody.use { it.write(payload) }
        }
        server.start()
        try {
            val url = "http://127.0.0.1:${server.address.port}"
            val client = AMSoft(apiKey = "example-key", baseUrl = url)
            val error = assertFailsWith<AMSoftError> {
                client.speech.assessPronunciation(
                    "RIFF".toByteArray(), "Good morning.",
                )
            }
            assertEquals(429, error.status)
            assertEquals("speech_quota", error.code)
            assertEquals("9", error.retryAfter)
            assertEquals("Try again.", error.message)
        } finally {
            server.stop(0)
        }
    }
}
