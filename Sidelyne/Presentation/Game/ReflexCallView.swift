import SwiftUI

struct ReflexCallView: View {
    @State private var viewModel: ReflexCallViewModel
    @State private var coordinator = GameCoordinator()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(dependencies: AppDependencies) {
        _viewModel = State(initialValue: dependencies.makeReflexCallViewModel())
    }

    var body: some View {
        NavigationStack {
            ZStack {
                BroadcastAtmosphereBackground(intensity: 0.75)

                switch coordinator.route {
                case .briefing:
                    briefing
                case .playing:
                    playing
                case .debrief:
                    debrief
                }
            }
            .navigationTitle("Reflex Call")
            .navigationBarTitleDisplayMode(.inline)
            .task { await viewModel.load() }
        }
    }

    private var briefing: some View {
        VStack(spacing: 24) {
            Spacer()
            ZStack {
                Circle()
                    .stroke(AppColor.cyan.opacity(0.35), lineWidth: 2)
                    .frame(width: 170, height: 170)
                Image(systemName: "dot.radiowaves.left.and.right")
                    .font(.system(size: 66, weight: .black))
                    .foregroundStyle(AppColor.accent)
                    .symbolEffect(.pulse, options: reduceMotion ? .nonRepeating : .repeating)
            }
            Text("READ THE BOARD")
                .font(AppTypography.scoreDigits(size: 34))
                .foregroundStyle(AppColor.text)
            Text("Make five fast event calls. Accuracy, streaks, and reaction time build your control-room rating.")
                .font(AppTypography.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(AppColor.text.opacity(0.72))
                .padding(.horizontal, 28)
            progressStrip
            Button("Enter Control Room") {
                viewModel.startSession()
                coordinator.start()
            }
            .buttonStyle(ControlRoomButtonStyle())
            Spacer()
        }
        .padding(20)
    }

    private var playing: some View {
        VStack(spacing: 18) {
            HStack {
                Text("ROUND \(viewModel.roundsInSession + 1)/5")
                Spacer()
                Label("\(viewModel.streak)", systemImage: "bolt.fill")
                    .foregroundStyle(AppColor.accent)
            }
            .font(AppTypography.caption)
            .foregroundStyle(AppColor.text.opacity(0.72))

            shotClock

            VStack(alignment: .leading, spacing: 10) {
                Text("LIVE FEED")
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColor.cyan)
                Text(viewModel.challenge.prompt)
                    .font(AppTypography.title)
                    .foregroundStyle(AppColor.text)
                Text(viewModel.challenge.detail)
                    .font(AppTypography.body)
                    .foregroundStyle(AppColor.text.opacity(0.7))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
            .background(AppColor.surface.opacity(0.95))
            .overlay(alignment: .bottom) {
                Rectangle().fill(AppColor.cyan).frame(height: 2)
            }
            .clipShape(RoundedRectangle(cornerRadius: 8))

            ForEach(viewModel.challenge.options) { option in
                Button {
                    Task { await viewModel.select(option) }
                } label: {
                    HStack {
                        Image(systemName: option.symbolName)
                        Text(option.label.uppercased())
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(ControlRoomButtonStyle(color: AppColor.cyan))
                .disabled(viewModel.lastResult != nil)
            }

            if let result = viewModel.lastResult {
                resultBanner(result)
            }
            Spacer()
        }
        .padding(20)
    }

    private var shotClock: some View {
        TimelineView(.animation(minimumInterval: reduceMotion ? 1 : 0.05)) { context in
            let pulse = reduceMotion ? 1.0 : 0.78 + (sin(context.date.timeIntervalSinceReferenceDate * 5) + 1) * 0.11
            Text(String(format: "%02d", viewModel.remainingShotClock))
                .font(AppTypography.scoreDigits(size: 52))
                .foregroundStyle(viewModel.remainingShotClock <= 1 ? AppColor.accent : AppColor.cyan)
                .opacity(pulse)
                .frame(width: 112, height: 72)
                .background(Color.black)
                .overlay(Rectangle().stroke(AppColor.accent.opacity(0.45), lineWidth: 2))
                .contentTransition(.numericText())
        }
        .accessibilityLabel("Shot clock \(viewModel.remainingShotClock) seconds")
    }

    private func resultBanner(_ result: ReflexCallResult) -> some View {
        Button {
            if viewModel.sessionIsComplete {
                coordinator.showDebrief()
            } else {
                viewModel.advance()
            }
        } label: {
            HStack {
                Image(systemName: result.isCorrect ? "checkmark.circle.fill" : "xmark.octagon.fill")
                Text(result.isCorrect ? "Correct · \(result.reactionMilliseconds) ms" : "Missed call")
                Spacer()
                Text(viewModel.sessionIsComplete ? "Debrief" : "Next")
            }
            .font(AppTypography.headline)
            .padding(16)
            .foregroundStyle(Color.black)
            .background(result.isCorrect ? AppColor.cyan : AppColor.accent)
        }
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private var debrief: some View {
        VStack(spacing: 24) {
            Spacer()
            Text("TRANSMISSION COMPLETE")
                .font(AppTypography.scoreDigits(size: 30))
                .foregroundStyle(AppColor.cyan)
            progressStrip
            Button("Run Another Set") {
                viewModel.startSession()
                coordinator.playAgain()
            }
            .buttonStyle(ControlRoomButtonStyle())
            Button("Return to Briefing") {
                coordinator.returnToBriefing()
            }
            .foregroundStyle(AppColor.text.opacity(0.7))
            Spacer()
        }
        .padding(20)
    }

    private var progressStrip: some View {
        HStack(spacing: 12) {
            metric("Accuracy", "\(Int(viewModel.progress.accuracy * 100))%")
            metric("Best streak", "\(viewModel.progress.bestStreak)")
            metric(
                "Fastest",
                viewModel.progress.fastestReactionMilliseconds.map { "\($0) ms" } ?? "—"
            )
        }
    }

    private func metric(_ label: String, _ value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(AppTypography.clockDigits(size: 19))
                .foregroundStyle(AppColor.text)
            Text(label.uppercased())
                .font(.caption2.weight(.bold))
                .foregroundStyle(AppColor.text.opacity(0.5))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(AppColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }
}

#Preview {
    ReflexCallView(dependencies: PreviewSupport.dependencies)
}
