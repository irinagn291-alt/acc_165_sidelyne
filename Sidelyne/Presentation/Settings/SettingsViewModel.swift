import Foundation
import Observation

@Observable
@MainActor
final class SettingsViewModel {
    private let matchRepository: MatchRepository

    var errorMessage: String?
    var didResetData = false

    init(matchRepository: MatchRepository) {
        self.matchRepository = matchRepository
    }

    func resetAllData() async {
        do {
            let matches = try await matchRepository.fetchAllMatches()
            for match in matches {
                try await matchRepository.delete(matchID: match.id)
            }
            didResetData = true
        } catch {
            errorMessage = "Could not clear data."
        }
    }
}
