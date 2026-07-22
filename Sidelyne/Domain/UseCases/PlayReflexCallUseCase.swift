import Foundation

/// Scores a timed Reflex Call decision and persists progression.
struct PlayReflexCallUseCase {
    private let repository: GameProgressRepository

    init(repository: GameProgressRepository) {
        self.repository = repository
    }

    func execute(
        challenge: ReflexCallChallenge,
        selectedEvent: MatchEventType,
        reactionMilliseconds: Int,
        currentStreak: Int
    ) async throws -> ReflexCallResult {
        var progress = try await repository.loadProgress()
        let isCorrect = selectedEvent == challenge.correctEvent
        let clampedReaction = max(0, reactionMilliseconds)
        progress.roundsPlayed += 1
        progress.totalReactionMilliseconds += clampedReaction

        if isCorrect {
            progress.correctCalls += 1
            progress.bestStreak = max(progress.bestStreak, currentStreak + 1)
            progress.fastestReactionMilliseconds = min(
                progress.fastestReactionMilliseconds ?? clampedReaction,
                clampedReaction
            )
        }

        try await repository.saveProgress(progress)
        return ReflexCallResult(
            isCorrect: isCorrect,
            reactionMilliseconds: clampedReaction,
            updatedProgress: progress
        )
    }
}

/// Loads persisted Reflex Call progression.
struct LoadReflexCallProgressUseCase {
    private let repository: GameProgressRepository

    init(repository: GameProgressRepository) {
        self.repository = repository
    }

    func execute() async throws -> ReflexCallProgress {
        try await repository.loadProgress()
    }
}
