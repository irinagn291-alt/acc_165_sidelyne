import Foundation

/// Creates a new match for the given teams and sport-type template.
@MainActor
final class CreateMatchUseCase {
    private let matchRepository: MatchRepository

    init(matchRepository: MatchRepository) {
        self.matchRepository = matchRepository
    }

    func execute(homeTeamName: String, awayTeamName: String, sport: SportType) async throws -> Match {
        let match = Match(
            homeTeamName: homeTeamName.trimmingCharacters(in: .whitespacesAndNewlines),
            awayTeamName: awayTeamName.trimmingCharacters(in: .whitespacesAndNewlines),
            sport: sport
        )
        try await matchRepository.save(match)
        return match
    }
}
