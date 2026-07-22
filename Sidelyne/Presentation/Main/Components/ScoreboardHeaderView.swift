import SwiftUI

/// The fixed "table" at the top of the split-view: team names, big score
/// digits, the running clock, and period/clock controls.
struct ScoreboardHeaderView: View {
    let match: Match
    let formattedClock: String
    let onStart: () -> Void
    let onTogglePause: () -> Void
    let onEndPeriod: () -> Void
    let onStartNextPeriod: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            HStack(alignment: .center) {
                teamScore(name: match.homeTeamName, score: match.homeScore)
                Spacer()
                VStack(spacing: 4) {
                    Text(match.periodStatusLabel.uppercased())
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColor.accent)
                    Text(formattedClock)
                        .font(AppTypography.clockDigits(size: 30))
                        .foregroundStyle(AppColor.text)
                }
                Spacer()
                teamScore(name: match.awayTeamName, score: match.awayScore)
            }

            controlsRow
        }
        .padding(20)
        .background(AppColor.primary)
        .clipShape(RoundedRectangle(cornerRadius: AppMetrics.cornerRadius))
        .padding(.horizontal, 16)
        .padding(.top, 12)
    }

    private func teamScore(name: String, score: Int) -> some View {
        VStack(spacing: 6) {
            Text(name)
                .font(AppTypography.headline)
                .foregroundStyle(AppColor.text)
                .lineLimit(1)
                .frame(maxWidth: 110)
            Text("\(score)")
                .font(AppTypography.scoreDigits(size: 48))
                .foregroundStyle(AppColor.text)
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var controlsRow: some View {
        switch match.phase {
        case .notStarted:
            controlButton(title: "Start match", symbol: "play.fill", action: onStart)
        case .playing:
            HStack(spacing: 12) {
                controlButton(
                    title: match.clock.isRunning ? "Pause" : "Resume",
                    symbol: match.clock.isRunning ? "pause.fill" : "play.fill",
                    action: onTogglePause
                )
                controlButton(
                    title: match.isLastPeriod ? "End match" : "End \(match.sport.periodNoun)",
                    symbol: "flag.checkered",
                    action: onEndPeriod
                )
            }
        case .onBreak:
            controlButton(title: "Start next \(match.sport.periodNoun)", symbol: "arrow.clockwise", action: onStartNextPeriod)
        case .finished:
            Text("Match finished")
                .font(AppTypography.caption)
                .foregroundStyle(AppColor.text.opacity(0.7))
        }
    }

    private func controlButton(title: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(AppTypography.caption)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
        }
        .buttonStyle(.borderedProminent)
        .tint(AppColor.accent)
    }
}

#Preview {
    ScoreboardHeaderView(
        match: Match(homeTeamName: "Falcons", awayTeamName: "Dolphins", sport: .soccer),
        formattedClock: "12:34",
        onStart: {}, onTogglePause: {}, onEndPeriod: {}, onStartNextPeriod: {}
    )
    .background(AppColor.background)
}
