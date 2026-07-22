import Foundation

/// Reverts the most recently logged event, including the score if it was a goal.
@MainActor
final class UndoLastMatchEventUseCase {
    private let matchRepository: MatchRepository
    private let hapticsService: HapticsService

    init(matchRepository: MatchRepository, hapticsService: HapticsService) {
        self.matchRepository = matchRepository
        self.hapticsService = hapticsService
    }

    @discardableResult
    func execute(match: Match) async throws -> Match? {
        guard let removedEvent = try await matchRepository.deleteLastEvent(forMatch: match.id) else {
            return nil
        }

        var updatedMatch = match
        if removedEvent.type == .goal {
            switch removedEvent.team {
            case .home: updatedMatch.homeScore = max(0, updatedMatch.homeScore - 1)
            case .away: updatedMatch.awayScore = max(0, updatedMatch.awayScore - 1)
            }
            try await matchRepository.save(updatedMatch)
        }

        hapticsService.undoPerformed()
        return updatedMatch
    }
}
