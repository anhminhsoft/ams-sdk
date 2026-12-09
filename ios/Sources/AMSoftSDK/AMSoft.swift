import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public struct AMSoft: Sendable {
    public let speech: Speech

    public init(
        apiKey: String,
        baseURL: URL = URL(string: "https://amsoft.vn")!,
        session: URLSession = .shared
    ) throws {
        let key = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty else { throw URLError(.userAuthenticationRequired) }
        guard let endpoint = URL(
            string: "/api/v1/speech/pronunciation-assessment",
            relativeTo: baseURL
        )?.absoluteURL else { throw URLError(.badURL) }
        speech = Speech(apiKey: key, endpoint: endpoint, session: session)
    }
}

public struct AMSoftError: LocalizedError, Sendable {
    public let status: Int
    public let code: String
    public let message: String
    public let retryAfter: String?
    public var errorDescription: String? { message }
}

private struct ErrorResponse: Decodable {
    struct Details: Decodable {
        let code: String
        let message: String
    }

    let error: Details
}

private final class RefuseRedirects: NSObject, URLSessionTaskDelegate {
    func urlSession(
        _ session: URLSession,
        task: URLSessionTask,
        willPerformHTTPRedirection response: HTTPURLResponse,
        newRequest request: URLRequest,
        completionHandler: @escaping @Sendable (URLRequest?) -> Void
    ) {
        completionHandler(nil)
    }
}

public struct Speech: Sendable {
    fileprivate let apiKey: String
    fileprivate let endpoint: URL
    fileprivate let session: URLSession

    public func assessPronunciation(
        audio: Data,
        referenceText: String
    ) async throws -> PronunciationAssessment {
        let boundary = UUID().uuidString
        var request = URLRequest(url: endpoint, timeoutInterval: 60)
        request.httpMethod = "POST"
        request.setValue(
            "Bearer \(apiKey)", forHTTPHeaderField: "Authorization"
        )
        request.setValue(
            "multipart/form-data; boundary=\(boundary)",
            forHTTPHeaderField: "Content-Type"
        )
        let wavPart = "Content-Disposition: form-data; name=\"audio\"; "
            + "filename=\"recording.wav\"\r\nContent-Type: audio/wav\r\n\r\n"
        let referencePart = "Content-Disposition: form-data; "
            + "name=\"referenceText\"\r\n\r\n"
        var body = Data("--\(boundary)\r\n\(referencePart)".utf8)
        let recordingHeader = "\(referenceText)\r\n--\(boundary)\r\n\(wavPart)"
        body.append(Data(recordingHeader.utf8))
        body.append(audio)
        body.append(Data("\r\n--\(boundary)--\r\n".utf8))
        request.httpBody = body

        let (data, response) = try await session.data(
            for: request, delegate: RefuseRedirects()
        )
        guard let http = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        let decoder = JSONDecoder()
        if !(200..<300).contains(http.statusCode) {
            let error = try? decoder.decode(ErrorResponse.self, from: data)
            throw AMSoftError(
                status: http.statusCode,
                code: error?.error.code ?? "http_error",
                message: error?.error.message
                    ?? "AMSoft API returned HTTP \(http.statusCode).",
                retryAfter: http.value(forHTTPHeaderField: "Retry-After")
            )
        }
        guard let result = try? decoder.decode(
            PronunciationAssessment.self, from: data
        ) else {
            throw AMSoftError(
                status: http.statusCode,
                code: "invalid_response",
                message: "AMSoft API returned an invalid assessment.",
                retryAfter: nil
            )
        }
        return result
    }
}
