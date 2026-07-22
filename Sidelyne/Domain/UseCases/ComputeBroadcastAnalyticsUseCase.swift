import Foundation

struct MomentumPoint: Identifiable, Equatable, Sendable {
    let id: String
    let minute: Int
    let value: Int
}

struct EventHeatBucket: Identifiable, Equatable, Sendable {
    let id: Int
    let startMinute: Int
    let eventCount: Int
}

struct PlayerImpact: Identifiable, Equatable, Sendable {
    let id: String
    let playerName: String
    let score: Int
}

struct MatchTrendPoint: Identifiable, Equatable, Sendable {
    let id: UUID
    let date: Date
    let scoreMargin: Int
}

struct BroadcastAnalyticsSnapshot: Equatable, Sendable {
    let matchCount: Int
    let momentum: [MomentumPoint]
    let eventHeat: [EventHeatBucket]
    let playerImpact: [PlayerImpact]
    let disciplineEvents: Int
    let firstPeriodEvents: Int
    let laterPeriodEvents: Int
    let trends: [MatchTrendPoint]

    static let empty = BroadcastAnalyticsSnapshot(
        matchCount: 0,
        momentum: [],
        eventHeat: [],
        playerImpact: [],
        disciplineEvents: 0,
        firstPeriodEvents: 0,
        laterPeriodEvents: 0,
        trends: []
    )
}

/// Builds control-room analytics from match and event repositories.
struct ComputeBroadcastAnalyticsUseCase {
    private let matchRepository: MatchRepository

    init(matchRepository: MatchRepository) {
        self.matchRepository = matchRepository
    }

    func execute() async throws -> BroadcastAnalyticsSnapshot {
        let matches = try await matchRepository.fetchAllMatches()
        var allEvents: [MatchEvent] = []
        for match in matches {
            allEvents += try await matchRepository.fetchEvents(forMatch: match.id)
        }

        let chronologicalEvents = allEvents.sorted { $0.minute < $1.minute }
        var momentumValue = 0
        let momentum = chronologicalEvents.map { event in
            momentumValue += eventWeight(event)
            return MomentumPoint(
                id: "\(event.id.uuidString)-\(event.minute)",
                minute: event.minute,
                value: momentumValue
            )
        }

        let heat = stride(from: 0, through: 80, by: 10).map { start in
            EventHeatBucket(
                id: start,
                startMinute: start,
                eventCount: allEvents.filter { $0.minute >= start && $0.minute < start + 10 }.count
            )
        }

        let impacts = Dictionary(grouping: allEvents.compactMap { event -> (String, Int)? in
            guard let name = event.playerName else { return nil }
            let weight: Int
            switch event.type {
            case .goal: weight = 5
            case .substitution: weight = 2
            case .foul: weight = -1
            case .yellowCard: weight = -2
            case .redCard: weight = -5
            }
            return (name, weight)
        }, by: \.0)
            .map { name, values in
                PlayerImpact(id: name, playerName: name, score: values.reduce(0) { $0 + $1.1 })
            }
            .sorted { $0.score > $1.score }

        let discipline = allEvents.filter {
            $0.type == .foul || $0.type == .yellowCard || $0.type == .redCard
        }.count

        let firstPeriod = allEvents.filter { $0.minute <= 45 }.count
        let trends = matches
            .filter(\.isFinished)
            .sorted { $0.createdAt < $1.createdAt }
            .map {
                MatchTrendPoint(
                    id: $0.id,
                    date: $0.createdAt,
                    scoreMargin: $0.homeScore - $0.awayScore
                )
            }

        return BroadcastAnalyticsSnapshot(
            matchCount: matches.count,
            momentum: momentum,
            eventHeat: heat,
            playerImpact: Array(impacts.prefix(5)),
            disciplineEvents: discipline,
            firstPeriodEvents: firstPeriod,
            laterPeriodEvents: allEvents.count - firstPeriod,
            trends: trends
        )
    }

    private func eventWeight(_ event: MatchEvent) -> Int {
        let direction = event.team == .home ? 1 : -1
        switch event.type {
        case .goal: return 4 * direction
        case .substitution: return direction
        case .foul, .yellowCard: return -direction
        case .redCard: return -2 * direction
        }
    }
}
