import SwiftUI

/// Large, one-handed tap buttons for logging events, split by team side.
struct EventButtonGridView: View {
    let match: Match
    let isMatchActive: Bool
    let onTap: (MatchEventType, MatchTeamSide) -> Void

    var body: some View {
        HStack(spacing: 12) {
            teamColumn(side: .home, name: match.homeTeamName)
            teamColumn(side: .away, name: match.awayTeamName)
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .disabled(!isMatchActive)
        .opacity(isMatchActive ? 1 : 0.4)
    }

    private func teamColumn(side: MatchTeamSide, name: String) -> some View {
        VStack(spacing: 8) {
            Text(name)
                .font(AppTypography.caption)
                .foregroundStyle(AppColor.text.opacity(0.7))
                .lineLimit(1)

            Button {
                onTap(.goal, side)
            } label: {
                Text(MatchEventType.goal.buttonTitle)
                    .font(AppTypography.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
            }
            .buttonStyle(.borderedProminent)
            .tint(AppColor.accent)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach([MatchEventType.foul, .yellowCard, .redCard, .substitution], id: \.self) { type in
                    Button {
                        onTap(type, side)
                    } label: {
                        Text(type.buttonTitle)
                            .font(AppTypography.caption)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.bordered)
                    .tint(AppColor.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    EventButtonGridView(
        match: Match(homeTeamName: "Falcons", awayTeamName: "Dolphins", sport: .soccer, phase: .playing),
        isMatchActive: true,
        onTap: { _, _ in }
    )
    .background(AppColor.background)
}
