import Foundation

/// Persistence contract for per-match roster entries.
protocol PlayerRepository: Sendable {
    func fetchPlayers(forMatch matchID: UUID) async throws -> [Player]
    func save(_ player: Player) async throws
    func delete(playerID: UUID) async throws
}
