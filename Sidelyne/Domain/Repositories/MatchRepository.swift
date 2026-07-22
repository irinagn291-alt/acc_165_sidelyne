import Foundation

/// Persistence contract for matches and their logged events.
protocol MatchRepository: Sendable {
    func fetchAllMatches() async throws -> [Match]
    func fetchMatch(id: UUID) async throws -> Match?
    func save(_ match: Match) async throws
    func delete(matchID: UUID) async throws

    func fetchEvents(forMatch matchID: UUID) async throws -> [MatchEvent]
    func addEvent(_ event: MatchEvent) async throws
    func deleteLastEvent(forMatch matchID: UUID) async throws -> MatchEvent?
}
