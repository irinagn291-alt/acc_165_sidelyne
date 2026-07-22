import Foundation

/// Owns every transition of a match's period and clock state. The clock itself
/// (`MatchClockState`) always derives elapsed time from a stored start instant,
/// so pause/resume cycles never drift.
@MainActor
final class ManageMatchClockUseCase {
    private let matchRepository: MatchRepository

    init(matchRepository: MatchRepository) {
        self.matchRepository = matchRepository
    }

    func start(match: Match) async throws -> Match {
        var updatedMatch = match
        updatedMatch.phase = .playing
        updatedMatch.clock.start()
        try await matchRepository.save(updatedMatch)
        return updatedMatch
    }

    func togglePause(match: Match) async throws -> Match {
        guard match.phase == .playing else { return match }
        var updatedMatch = match
        if updatedMatch.clock.isRunning {
            updatedMatch.clock.pause()
        } else {
            updatedMatch.clock.start()
        }
        try await matchRepository.save(updatedMatch)
        return updatedMatch
    }

    /// Ends the current period: pauses the clock and either moves to a break
    /// or finishes the match if it was the final period.
    func endPeriod(match: Match) async throws -> Match {
        var updatedMatch = match
        updatedMatch.clock.pause()
        updatedMatch.phase = updatedMatch.isLastPeriod ? .finished : .onBreak
        try await matchRepository.save(updatedMatch)
        return updatedMatch
    }

    func startNextPeriod(match: Match) async throws -> Match {
        guard match.phase == .onBreak else { return match }
        var updatedMatch = match
        updatedMatch.currentPeriodIndex += 1
        updatedMatch.clock.reset()
        updatedMatch.phase = .playing
        updatedMatch.clock.start()
        try await matchRepository.save(updatedMatch)
        return updatedMatch
    }

    func finishMatch(match: Match) async throws -> Match {
        var updatedMatch = match
        updatedMatch.clock.pause()
        updatedMatch.phase = .finished
        try await matchRepository.save(updatedMatch)
        return updatedMatch
    }
}
