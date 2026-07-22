import Foundation

/// A broadcast decision shown during a Reflex Call round.
struct ReflexCallChallenge: Identifiable, Equatable, Sendable {
    let id: UUID
    let prompt: String
    let detail: String
    let options: [MatchEventType]
    let correctEvent: MatchEventType

    init(
        id: UUID = UUID(),
        prompt: String,
        detail: String,
        options: [MatchEventType],
        correctEvent: MatchEventType
    ) {
        self.id = id
        self.prompt = prompt
        self.detail = detail
        self.options = options
        self.correctEvent = correctEvent
    }
}

/// Persisted progression for the Reflex Call training room.
struct ReflexCallProgress: Codable, Equatable, Sendable {
    var roundsPlayed: Int
    var correctCalls: Int
    var bestStreak: Int
    var fastestReactionMilliseconds: Int?
    var totalReactionMilliseconds: Int

    static let empty = ReflexCallProgress(
        roundsPlayed: 0,
        correctCalls: 0,
        bestStreak: 0,
        fastestReactionMilliseconds: nil,
        totalReactionMilliseconds: 0
    )

    var accuracy: Double {
        roundsPlayed == 0 ? 0 : Double(correctCalls) / Double(roundsPlayed)
    }

    var averageReactionMilliseconds: Int? {
        roundsPlayed == 0 ? nil : totalReactionMilliseconds / roundsPlayed
    }
}

/// Result produced after one timed broadcast decision.
struct ReflexCallResult: Equatable, Sendable {
    let isCorrect: Bool
    let reactionMilliseconds: Int
    let updatedProgress: ReflexCallProgress
}
