import Foundation

/// Aggregates results across all finished matches into per-team statistics
/// for the dashboard charts.
@MainActor
final class ComputeTeamStatisticsUseCase {
    private let matchRepository: MatchRepository

    init(matchRepository: MatchRepository) {
        self.matchRepository = matchRepository
    }

    func execute() async throws -> [TeamStatistics] {
        let matches = try await matchRepository.fetchAllMatches().filter(\.isFinished)
        var statsByTeamName: [String: TeamStatistics] = [:]

        for match in matches {
            var homeStats = statsByTeamName[match.homeTeamName] ?? TeamStatistics(teamName: match.homeTeamName)
            homeStats.accumulate(goalsScored: match.homeScore, goalsConceded: match.awayScore)
            statsByTeamName[match.homeTeamName] = homeStats

            var awayStats = statsByTeamName[match.awayTeamName] ?? TeamStatistics(teamName: match.awayTeamName)
            awayStats.accumulate(goalsScored: match.awayScore, goalsConceded: match.homeScore)
            statsByTeamName[match.awayTeamName] = awayStats
        }

        return statsByTeamName.values.sorted { $0.goalsScored > $1.goalsScored }
    }
}
