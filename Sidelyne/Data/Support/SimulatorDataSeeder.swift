import Foundation
import SwiftData

@MainActor
enum SimulatorDataSeeder {
    static let version = 1
    private static let versionKey = "sidelyne.simulatorSeedVersion"

    static func seedIfNeeded(modelContext: ModelContext) {
        #if targetEnvironment(simulator)
        guard UserDefaults.standard.integer(forKey: versionKey) < version else { return }
        apply(modelContext: modelContext)
        UserDefaults.standard.set(version, forKey: versionKey)
        #endif
    }

    #if targetEnvironment(simulator)
    private static func apply(modelContext: ModelContext) {
        let existing = (try? modelContext.fetch(FetchDescriptor<MatchModel>())) ?? []
        guard existing.isEmpty else {
            UserDefaults.standard.set(version, forKey: versionKey)
            return
        }

        seedMatch(
            context: modelContext,
            home: "North Harbor FC",
            away: "Riverdale United",
            sport: .soccer,
            daysAgo: 2,
            homeScore: 2,
            awayScore: 1,
            homePlayers: ["Maya Chen", "Alex Rivera", "Sam Okafor"],
            awayPlayers: ["Jordan Blake", "Casey Nguyen", "Riley Brooks"],
            events: [
                (.goal, .home, "Maya Chen", 12),
                (.foul, .away, "Jordan Blake", 18),
                (.yellowCard, .away, "Casey Nguyen", 24),
                (.goal, .away, "Riley Brooks", 37),
                (.substitution, .home, "Sam Okafor", 55),
                (.goal, .home, "Alex Rivera", 71)
            ]
        )

        seedMatch(
            context: modelContext,
            home: "Cedar City",
            away: "Westbridge",
            sport: .soccer,
            daysAgo: 5,
            homeScore: 0,
            awayScore: 0,
            homePlayers: ["Taylor Kim", "Morgan Ellis"],
            awayPlayers: ["Jamie Soto", "Drew Patel"],
            events: [
                (.foul, .home, "Taylor Kim", 9),
                (.yellowCard, .home, "Morgan Ellis", 33),
                (.foul, .away, "Jamie Soto", 48),
                (.substitution, .away, "Drew Patel", 62)
            ]
        )

        seedMatch(
            context: modelContext,
            home: "Harbor Lights",
            away: "Summit SC",
            sport: .futsal,
            daysAgo: 9,
            homeScore: 3,
            awayScore: 2,
            homePlayers: ["Maya Chen", "Quinn Avery"],
            awayPlayers: ["Noah Pierce", "Avery Cole"],
            events: [
                (.goal, .home, "Maya Chen", 4),
                (.goal, .away, "Noah Pierce", 11),
                (.goal, .home, "Quinn Avery", 19),
                (.goal, .away, "Avery Cole", 27),
                (.redCard, .away, "Noah Pierce", 30),
                (.goal, .home, "Maya Chen", 35)
            ]
        )

        try? modelContext.save()
    }

    private static func seedMatch(
        context: ModelContext,
        home: String,
        away: String,
        sport: SportType,
        daysAgo: Int,
        homeScore: Int,
        awayScore: Int,
        homePlayers: [String],
        awayPlayers: [String],
        events: [(MatchEventType, MatchTeamSide, String, Int)]
    ) {
        let matchID = UUID()
        let createdAt = Calendar.current.date(byAdding: .day, value: -daysAgo, to: .now) ?? .now
        let match = MatchModel(
            id: matchID,
            homeTeamName: home,
            awayTeamName: away,
            sportRaw: sport.rawValue,
            createdAt: createdAt,
            phaseRaw: MatchPhase.finished.rawValue,
            currentPeriodIndex: max(0, sport.periodCount - 1),
            clockAccumulatedSeconds: Double(sport.periodCount * 45 * 60),
            clockRunStartedAt: nil,
            homeScore: homeScore,
            awayScore: awayScore
        )
        context.insert(match)

        var playerIDs: [String: UUID] = [:]
        for name in homePlayers {
            let id = UUID()
            playerIDs[name] = id
            let player = PlayerModel(
                id: id,
                matchID: matchID,
                name: name,
                teamRaw: MatchTeamSide.home.rawValue,
                minutesPlayed: 80
            )
            player.match = match
            context.insert(player)
        }
        for name in awayPlayers {
            let id = UUID()
            playerIDs[name] = id
            let player = PlayerModel(
                id: id,
                matchID: matchID,
                name: name,
                teamRaw: MatchTeamSide.away.rawValue,
                minutesPlayed: 75
            )
            player.match = match
            context.insert(player)
        }

        for (type, side, playerName, minute) in events {
            let event = MatchEventModel(
                id: UUID(),
                matchID: matchID,
                typeRaw: type.rawValue,
                teamRaw: side.rawValue,
                playerID: playerIDs[playerName],
                playerName: playerName,
                minute: minute,
                createdAt: createdAt.addingTimeInterval(TimeInterval(minute * 60))
            )
            event.match = match
            context.insert(event)
        }
    }
    #endif
}
