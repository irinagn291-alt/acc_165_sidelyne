import Foundation
import SwiftData

/// `ModelContext`-backed implementation of `MatchRepository`.
final class SwiftDataMatchRepository: MatchRepository, @unchecked Sendable {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    @MainActor
    func fetchAllMatches() async throws -> [Match] {
        let descriptor = FetchDescriptor<MatchModel>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        return try modelContext.fetch(descriptor).map { $0.toDomain() }
    }

    @MainActor
    func fetchMatch(id: UUID) async throws -> Match? {
        let targetID = id
        let descriptor = FetchDescriptor<MatchModel>(predicate: #Predicate { $0.id == targetID })
        return try modelContext.fetch(descriptor).first?.toDomain()
    }

    @MainActor
    func save(_ match: Match) async throws {
        let targetID = match.id
        let descriptor = FetchDescriptor<MatchModel>(predicate: #Predicate { $0.id == targetID })
        if let existingModel = try modelContext.fetch(descriptor).first {
            existingModel.update(from: match)
        } else {
            modelContext.insert(match.toModel())
        }
        try modelContext.save()
    }

    @MainActor
    func delete(matchID: UUID) async throws {
        let targetID = matchID
        let descriptor = FetchDescriptor<MatchModel>(predicate: #Predicate { $0.id == targetID })
        guard let existingModel = try modelContext.fetch(descriptor).first else { return }
        modelContext.delete(existingModel)
        try modelContext.save()
    }

    @MainActor
    func fetchEvents(forMatch matchID: UUID) async throws -> [MatchEvent] {
        let targetID = matchID
        let descriptor = FetchDescriptor<MatchEventModel>(
            predicate: #Predicate { $0.matchID == targetID },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try modelContext.fetch(descriptor).map { $0.toDomain() }
    }

    @MainActor
    func addEvent(_ event: MatchEvent) async throws {
        let eventModel = event.toModel()
        let targetID = event.matchID
        let matchDescriptor = FetchDescriptor<MatchModel>(predicate: #Predicate { $0.id == targetID })
        eventModel.match = try modelContext.fetch(matchDescriptor).first
        modelContext.insert(eventModel)
        try modelContext.save()
    }

    @MainActor
    func deleteLastEvent(forMatch matchID: UUID) async throws -> MatchEvent? {
        let targetID = matchID
        let descriptor = FetchDescriptor<MatchEventModel>(
            predicate: #Predicate { $0.matchID == targetID },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        guard let lastEventModel = try modelContext.fetch(descriptor).first else { return nil }
        let domainEvent = lastEventModel.toDomain()
        modelContext.delete(lastEventModel)
        try modelContext.save()
        return domainEvent
    }
}
