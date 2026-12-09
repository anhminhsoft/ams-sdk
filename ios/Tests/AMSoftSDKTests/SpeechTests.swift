import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import XCTest
import AMSoftSDK

private final class QuotaResponse: URLProtocol, @unchecked Sendable {
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(
        for request: URLRequest
    ) -> URLRequest { request }
    override func stopLoading() {}

    override func startLoading() {
        XCTAssertEqual(
            request.url?.path, "/api/v1/speech/pronunciation-assessment"
        )
        XCTAssertEqual(request.httpMethod, "POST")
        XCTAssertEqual(
            request.value(forHTTPHeaderField: "Authorization"),
            "Bearer example-key"
        )
        XCTAssertTrue(
            request.value(forHTTPHeaderField: "Content-Type")?.hasPrefix(
                "multipart/form-data; boundary="
            ) ?? false
        )
        let response = HTTPURLResponse(
            url: request.url!,
            statusCode: 429,
            httpVersion: "HTTP/1.1",
            headerFields: ["Retry-After": "9"]
        )!
        let error = #"{"error":{"code":"speech_quota","message":"Try again."}}"#
        client?.urlProtocol(
            self, didReceive: response, cacheStoragePolicy: .notAllowed
        )
        client?.urlProtocol(self, didLoad: Data(error.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }
}

final class SpeechTests: XCTestCase {
    func testExposesAPIErrors() async throws {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [QuotaResponse.self]
        let client = try AMSoft(
            apiKey: "example-key",
            session: URLSession(configuration: configuration)
        )
        do {
            _ = try await client.speech.assessPronunciation(
                audio: Data("RIFF".utf8), referenceText: "Good morning."
            )
            XCTFail("Expected the quota error")
        } catch let error as AMSoftError {
            XCTAssertEqual(error.status, 429)
            XCTAssertEqual(error.code, "speech_quota")
            XCTAssertEqual(error.retryAfter, "9")
            XCTAssertEqual(error.message, "Try again.")
        }
    }
}
