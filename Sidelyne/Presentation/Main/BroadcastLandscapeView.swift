import SwiftUI

/// Full-screen landscape control-room console for live match calling.
struct BroadcastLandscapeView: View {
    @Bindable var viewModel: ScoreboardViewModel
    let onClose: () -> Void
    let onEvent: (MatchEventType, MatchTeamSide) -> Void

    var body: some View {
        GeometryReader { geo in
            ZStack {
                BroadcastAtmosphereBackground(intensity: 0.7)

                VStack(spacing: 0) {
                    topBar
                    HStack(alignment: .top, spacing: 16) {
                        sidePanel(team: .home)
                        centerBoard
                            .frame(maxWidth: geo.size.width * 0.42)
                        sidePanel(team: .away)
                    }
                    .padding(16)
                    Spacer(minLength: 0)
                }
            }
        }
        .preferredColorScheme(.dark)
        .statusBarHidden(true)
    }

    private var topBar: some View {
        HStack {
            Label("ON AIR", systemImage: "dot.radiowaves.left.and.right")
                .font(AppTypography.caption)
                .foregroundStyle(AppColor.cyan)
            Spacer()
            Text(viewModel.match.periodStatusLabel.uppercased())
                .font(AppTypography.caption)
                .foregroundStyle(AppColor.accent)
            Text(viewModel.formattedClock)
                .font(AppTypography.scoreDigits(size: 28))
                .foregroundStyle(AppColor.text)
                .padding(.horizontal, 10)
            Spacer()
            Button("Exit Board", action: onClose)
                .font(AppTypography.caption)
                .foregroundStyle(AppColor.text.opacity(0.7))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(AppColor.primary.opacity(0.95))
        .overlay(alignment: .bottom) {
            Rectangle().fill(AppColor.accent).frame(height: 2)
        }
    }

    private var centerBoard: some View {
        VStack(spacing: 18) {
            HStack {
                Text(viewModel.match.homeTeamName)
                    .font(AppTypography.headline)
                    .foregroundStyle(AppColor.text)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("\(viewModel.match.homeScore) — \(viewModel.match.awayScore)")
                    .font(AppTypography.scoreDigits(size: 54))
                    .foregroundStyle(AppColor.cyan)
                Text(viewModel.match.awayTeamName)
                    .font(AppTypography.headline)
                    .foregroundStyle(AppColor.text)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .padding(18)
            .background(AppColor.surface)
            .overlay(Rectangle().stroke(AppColor.cyan.opacity(0.35), lineWidth: 1))

            EventFeedView(match: viewModel.match, events: Array(viewModel.events.prefix(6)))
                .frame(maxHeight: 180)
        }
    }

    private func sidePanel(team: MatchTeamSide) -> some View {
        VStack(spacing: 10) {
            Text(team == .home ? "HOME CALLS" : "AWAY CALLS")
                .font(.caption2.weight(.black))
                .foregroundStyle(team == .home ? AppColor.cyan : AppColor.accent)
            ForEach([MatchEventType.goal, .yellowCard, .redCard, .foul, .substitution]) { type in
                Button {
                    onEvent(type, team)
                } label: {
                    Label(type.label, systemImage: type.symbolName)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(ControlRoomButtonStyle(
                    color: team == .home ? AppColor.cyan : AppColor.accent
                ))
                .disabled(viewModel.match.phase != .playing)
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity)
    }
}
