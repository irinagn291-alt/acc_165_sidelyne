import SwiftUI

/// A playable, directed broadcast rehearsal completed before first launch.
struct OnboardingView: View {
    @State private var viewModel = OnboardingViewModel()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let onFinish: () -> Void

    var body: some View {
        ZStack {
            BroadcastAtmosphereBackground(intensity: 0.9)

            VStack(spacing: 20) {
                header
                Group {
                    switch viewModel.step {
                    case .teams: teamSetup
                    case .clock: clockControl
                    case .events: eventRehearsal
                    case .report: reportPreview
                    }
                }
                .transition(reduceMotion ? .opacity : .asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)
                ))

                Spacer(minLength: 0)
                Button(viewModel.step == .report ? "Open Control Room" : "Continue") {
                    withAnimation(reduceMotion ? nil : .snappy) {
                        viewModel.advance(onFinish: onFinish)
                    }
                }
                .buttonStyle(ControlRoomButtonStyle())
                .disabled(!viewModel.canAdvance)
                .opacity(viewModel.canAdvance ? 1 : 0.45)
            }
            .padding(22)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
    }

    private var header: some View {
        VStack(spacing: 12) {
            HStack {
                Label("DIRECTED REHEARSAL", systemImage: "dot.radiowaves.left.and.right")
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColor.cyan)
                Spacer()
                if viewModel.step != .report {
                    Button("Skip") { viewModel.skipToReport() }
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColor.text.opacity(0.65))
                }
            }
            ProgressView(value: viewModel.progress)
                .tint(AppColor.accent)
        }
    }

    private var teamSetup: some View {
        VStack(alignment: .leading, spacing: 18) {
            title("Name the teams", subtitle: "Build the lower-third identity for your first broadcast.")
            TextField("Home team", text: $viewModel.homeTeamName, prompt: Text("Home team").foregroundStyle(AppColor.text.opacity(0.35)))
                .textFieldStyle(BroadcastFieldStyle())
            TextField("Away team", text: $viewModel.awayTeamName, prompt: Text("Away team").foregroundStyle(AppColor.text.opacity(0.35)))
                .textFieldStyle(BroadcastFieldStyle())
            lowerThird
        }
    }

    private var clockControl: some View {
        VStack(spacing: 22) {
            title("Roll the match clock", subtitle: "Take the broadcast live when officials signal kickoff.")
            Text(viewModel.clockStarted ? "00:01" : "00:00")
                .font(AppTypography.scoreDigits(size: 72))
                .foregroundStyle(viewModel.clockStarted ? AppColor.cyan : AppColor.text)
                .contentTransition(.numericText())
            Button(viewModel.clockStarted ? "ON AIR" : "Start Clock") {
                withAnimation { viewModel.startClock() }
            }
            .buttonStyle(ControlRoomButtonStyle(color: viewModel.clockStarted ? AppColor.cyan : AppColor.accent))
        }
    }

    private var eventRehearsal: some View {
        VStack(alignment: .leading, spacing: 16) {
            title("Call the key events", subtitle: "Log one goal, card, and substitution to complete the feed.")
            ForEach([MatchEventType.goal, .yellowCard, .substitution], id: \.self) { event in
                Button {
                    withAnimation(.bouncy) { viewModel.log(event) }
                } label: {
                    HStack {
                        Image(systemName: event.symbolName)
                        Text(event.label)
                        Spacer()
                        Image(systemName: viewModel.loggedEvents.contains(event) ? "checkmark.circle.fill" : "circle")
                    }
                }
                .buttonStyle(ControlRoomButtonStyle(
                    color: viewModel.loggedEvents.contains(event) ? AppColor.cyan : AppColor.accent
                ))
            }
        }
    }

    private var reportPreview: some View {
        VStack(alignment: .leading, spacing: 18) {
            title("Your report is ready", subtitle: "Live events become a clean, shareable post-match PDF.")
            VStack(spacing: 14) {
                HStack {
                    Text("FINAL")
                    Spacer()
                    Text("\(viewModel.homeTeamName)  1 — 0  \(viewModel.awayTeamName)")
                }
                .font(AppTypography.headline)
                Divider().overlay(AppColor.secondary)
                reportRow("Goal", value: "12′ · Home")
                reportRow("Yellow card", value: "24′ · Away")
                reportRow("Substitution", value: "37′ · Home")
            }
            .padding(20)
            .foregroundStyle(AppColor.text)
            .background(AppColor.surface)
            .overlay(alignment: .top) { Rectangle().fill(AppColor.accent).frame(height: 4) }
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }

    private var lowerThird: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("NEXT MATCH")
                    .font(.caption2.weight(.black))
                    .foregroundStyle(AppColor.cyan)
                Text("\(viewModel.homeTeamName)  vs  \(viewModel.awayTeamName)")
                    .font(AppTypography.headline)
                    .foregroundStyle(AppColor.text)
            }
            Spacer()
            Image(systemName: "antenna.radiowaves.left.and.right")
                .foregroundStyle(AppColor.accent)
        }
        .padding(16)
        .background(AppColor.surface)
        .overlay(alignment: .bottom) { Rectangle().fill(AppColor.cyan).frame(height: 2) }
    }

    private func title(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(AppTypography.largeTitle)
                .foregroundStyle(AppColor.text)
            Text(subtitle)
                .font(AppTypography.body)
                .foregroundStyle(AppColor.text.opacity(0.68))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func reportRow(_ label: String, value: String) -> some View {
        HStack {
            Text(label)
            Spacer()
            Text(value).foregroundStyle(AppColor.text.opacity(0.65))
        }
        .font(AppTypography.body)
    }
}

private struct BroadcastFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .font(AppTypography.headline)
            .padding(16)
            .foregroundStyle(AppColor.text)
            .background(AppColor.surface)
            .overlay(Rectangle().stroke(AppColor.secondary, lineWidth: 1))
    }
}

#Preview {
    OnboardingView(onFinish: {})
}
