import Foundation
import Observation

@Observable
@MainActor
final class CreateMatchViewModel {
    private let createMatchUseCase: CreateMatchUseCase

    var homeTeamName: String = ""
    var awayTeamName: String = ""
    var selectedSport: SportType = .soccer
    private(set) var isSaving = false
    var errorMessage: String?

    init(createMatchUseCase: CreateMatchUseCase) {
        self.createMatchUseCase = createMatchUseCase
    }

    var canCreate: Bool {
        !homeTeamName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !awayTeamName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func createMatch() async -> Match? {
        guard canCreate else { return nil }
        isSaving = true
        defer { isSaving = false }
        do {
            return try await createMatchUseCase.execute(
                homeTeamName: homeTeamName,
                awayTeamName: awayTeamName,
                sport: selectedSport
            )
        } catch {
            errorMessage = "Could not create the match."
            return nil
        }
    }
}
