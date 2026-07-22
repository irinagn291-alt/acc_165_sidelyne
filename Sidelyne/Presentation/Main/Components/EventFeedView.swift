import SwiftUI

/// Scrollable event log shown below the fixed scoreboard header.
struct EventFeedView: View {
    let match: Match
    let events: [MatchEvent]

    var body: some View {
        if events.isEmpty {
            EmptyStateView(
                symbolName: "list.bullet.rectangle",
                title: "Event feed is empty",
                message: "Tap an event button and it will appear here instantly."
            )
        } else {
            List(events) { event in
                EventRow(match: match, event: event)
                    .listRowBackground(AppColor.surface)
            }
            .scrollContentBackground(.hidden)
            .listStyle(.plain)
        }
    }
}

private struct EventRow: View {
    let match: Match
    let event: MatchEvent

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: event.type.symbolName)
                .foregroundStyle(AppColor.accent)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(event.type.label)
                    .font(AppTypography.body)
                    .foregroundStyle(AppColor.text)
                Text(eventSubtitle)
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColor.text.opacity(0.6))
            }

            Spacer()

            Text("\(event.minute)′")
                .font(AppTypography.clockDigits(size: 16))
                .foregroundStyle(AppColor.text.opacity(0.8))
        }
        .padding(.vertical, 4)
    }

    private var eventSubtitle: String {
        let teamName = match.name(for: event.team)
        if let playerName = event.playerName {
            return "\(teamName) · \(playerName)"
        }
        return teamName
    }
}

#Preview {
    EventFeedView(
        match: Match(homeTeamName: "Falcons", awayTeamName: "Dolphins", sport: .soccer),
        events: [MatchEvent(matchID: UUID(), type: .goal, team: .home, playerName: "Rivera", minute: 12)]
    )
    .background(AppColor.background)
}
