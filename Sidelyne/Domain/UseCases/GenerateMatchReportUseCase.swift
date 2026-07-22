import Foundation

/// Builds the post-match PDF report for parents/staff from the match's
/// events and per-player statistics.
@MainActor
final class GenerateMatchReportUseCase {
    private let matchRepository: MatchRepository
    private let playerStatisticsUseCase: ComputePlayerStatisticsUseCase
    private let reportGenerator: MatchReportGenerating

    init(
        matchRepository: MatchRepository,
        playerStatisticsUseCase: ComputePlayerStatisticsUseCase,
        reportGenerator: MatchReportGenerating
    ) {
        self.matchRepository = matchRepository
        self.playerStatisticsUseCase = playerStatisticsUseCase
        self.reportGenerator = reportGenerator
    }

    func execute(match: Match) async throws -> URL {
        let events = try await matchRepository.fetchEvents(forMatch: match.id)
        let playerStatistics = try await playerStatisticsUseCase.execute(matchID: match.id)
        return try await reportGenerator.generateReport(match: match, events: events, players: playerStatistics)
    }
}
