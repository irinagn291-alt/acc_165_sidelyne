import Foundation
import Observation

@Observable
@MainActor
final class MatchListViewModel {
    private let matchRepository: MatchRepository

    private(set) var matches: [Match] = []
    private(set) var isLoading = false
    var errorMessage: String?

    init(matchRepository: MatchRepository) {
        self.matchRepository = matchRepository
    }

    func loadMatches() async {
        isLoading = true
        defer { isLoading = false }
        do {
            matches = try await matchRepository.fetchAllMatches()
        } catch {
            errorMessage = "Could not load matches."
        }
    }

    func deleteMatch(_ match: Match) async {
        do {
            try await matchRepository.delete(matchID: match.id)
            matches.removeAll { $0.id == match.id }
        } catch {
            errorMessage = "Could not delete the match."
        }
    }
}
