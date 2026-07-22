import Foundation

/// Aggregates the roster and logged events of a single match into per-player stats.
@MainActor
final class ComputePlayerStatisticsUseCase {
    private let matchRepository: MatchRepository
    private let playerRepository: PlayerRepository

    init(matchRepository: MatchRepository, playerRepository: PlayerRepository) {
        self.matchRepository = matchRepository
        self.playerRepository = playerRepository
    }

    func execute(matchID: UUID) async throws -> [PlayerStatistics] {
        let players = try await playerRepository.fetchPlayers(forMatch: matchID)
        let events = try await matchRepository.fetchEvents(forMatch: matchID)

        return players.map { player in
            let playerEvents = events.filter { $0.playerID == player.id }
            return PlayerStatistics(
                player: player,
                goals: playerEvents.filter { $0.type == .goal }.count,
                yellowCards: playerEvents.filter { $0.type == .yellowCard }.count,
                redCards: playerEvents.filter { $0.type == .redCard }.count,
                fouls: playerEvents.filter { $0.type == .foul }.count,
                substitutions: playerEvents.filter { $0.type == .substitution }.count
            )
        }
    }
}
