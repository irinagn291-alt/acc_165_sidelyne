import Foundation

/// Logs a single statistical event and, for goals, instantly updates the score.
@MainActor
final class LogMatchEventUseCase {
    private let matchRepository: MatchRepository
    private let hapticsService: HapticsService

    init(matchRepository: MatchRepository, hapticsService: HapticsService) {
        self.matchRepository = matchRepository
        self.hapticsService = hapticsService
    }

    @discardableResult
    func execute(
        match: Match,
        type: MatchEventType,
        team: MatchTeamSide,
        player: Player?,
        currentMinute: Int
    ) async throws -> Match {
        let event = MatchEvent(
            matchID: match.id,
            type: type,
            team: team,
            playerID: player?.id,
            playerName: player?.name,
            minute: currentMinute
        )
        try await matchRepository.addEvent(event)

        var updatedMatch = match
        if type == .goal {
            switch team {
            case .home: updatedMatch.homeScore += 1
            case .away: updatedMatch.awayScore += 1
            }
            try await matchRepository.save(updatedMatch)
        }

        hapticsService.eventLogged()
        return updatedMatch
    }
}
