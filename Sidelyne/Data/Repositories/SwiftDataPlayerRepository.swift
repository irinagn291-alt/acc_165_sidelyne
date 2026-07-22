import Foundation
import SwiftData

/// `ModelContext`-backed implementation of `PlayerRepository`.
final class SwiftDataPlayerRepository: PlayerRepository, @unchecked Sendable {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    @MainActor
    func fetchPlayers(forMatch matchID: UUID) async throws -> [Player] {
        let targetID = matchID
        let descriptor = FetchDescriptor<PlayerModel>(
            predicate: #Predicate { $0.matchID == targetID },
            sortBy: [SortDescriptor(\.name)]
        )
        return try modelContext.fetch(descriptor).map { $0.toDomain() }
    }

    @MainActor
    func save(_ player: Player) async throws {
        let playerID = player.id
        let descriptor = FetchDescriptor<PlayerModel>(predicate: #Predicate { $0.id == playerID })
        if let existingModel = try modelContext.fetch(descriptor).first {
            existingModel.name = player.name
            existingModel.teamRaw = player.team.rawValue
            existingModel.minutesPlayed = player.minutesPlayed
        } else {
            let model = player.toModel()
            let matchID = player.matchID
            let matchDescriptor = FetchDescriptor<MatchModel>(predicate: #Predicate { $0.id == matchID })
            model.match = try modelContext.fetch(matchDescriptor).first
            modelContext.insert(model)
        }
        try modelContext.save()
    }

    @MainActor
    func delete(playerID: UUID) async throws {
        let targetID = playerID
        let descriptor = FetchDescriptor<PlayerModel>(predicate: #Predicate { $0.id == targetID })
        guard let existingModel = try modelContext.fetch(descriptor).first else { return }
        modelContext.delete(existingModel)
        try modelContext.save()
    }
}
