import Foundation

public struct PronunciationAssessment: Decodable, Sendable {
    public let rubric: String
    public let locale: String
    public let score: Int
    public let scores: Scores
    public let words: [WordScore]
    public let feedback: [Feedback]
}

public struct Scores: Decodable, Sendable {
    public let accuracy: Int
    public let fluency: Int
    public let coverage: Int
}

public struct WordScore: Decodable, Sendable {
    public let word: String
    public let accuracy: Int?
    public let errorType: String
    public let startMs: Int?
    public let durationMs: Int?
    public let syllables: [SyllableScore]
    public let phonemes: [PhonemeScore]
}

public struct SyllableScore: Decodable, Sendable {
    public let syllable: String
    public let grapheme: String?
    public let accuracy: Int
    public let startMs: Int?
    public let durationMs: Int?
}

public struct PhonemeScore: Decodable, Sendable {
    public let phoneme: String
    public let accuracy: Int
    public let startMs: Int?
    public let durationMs: Int?
}

public struct Feedback: Decodable, Sendable {
    public let type: String
    public let message: String
    public let word: String?
    public let startMs: Int?
}
