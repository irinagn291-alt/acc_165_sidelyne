import SwiftUI

/// The split-view live scoreboard: fixed table at the top, large one-handed
/// tap buttons, and a scrolling event feed below — the app's main screen.
struct MatchSessionView: View {
    @State private var viewModel: ScoreboardViewModel
    @State private var isShowingRoster = false
    @State private var isShowingLandscapeBoard = false
    @State private var pendingEvent: PendingEvent?
    @State private var reportFile: ReportFile?

    init(dependencies: AppDependencies, match: Match) {
        _viewModel = State(initialValue: dependencies.makeScoreboardViewModel(match: match))
    }

    var body: some View {
        VStack(spacing: 0) {
            ScoreboardHeaderView(
                match: viewModel.match,
                formattedClock: viewModel.formattedClock,
                onStart: { Task { await viewModel.startMatch() } },
                onTogglePause: { Task { await viewModel.togglePause() } },
                onEndPeriod: { Task { await viewModel.endPeriod() } },
                onStartNextPeriod: { Task { await viewModel.startNextPeriod() } }
            )

            EventButtonGridView(
                match: viewModel.match,
                isMatchActive: viewModel.match.phase == .playing,
                onTap: handleTap
            )
            .padding(.bottom, 12)
            .padding(.top, 16)

            Divider().background(AppColor.secondary)

            EventFeedView(match: viewModel.match, events: viewModel.events)
        }
        .background(AppColor.background.ignoresSafeArea())
        .navigationTitle("\(viewModel.match.homeTeamName) — \(viewModel.match.awayTeamName)")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isShowingLandscapeBoard = true
                } label: {
                    Image(systemName: "rectangle.landscape.rotate")
                }
                .accessibilityLabel("Open landscape broadcast board")
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    Task { await viewModel.undoLastEvent() }
                } label: {
                    Image(systemName: "arrow.uturn.backward.circle.fill")
                }
                .disabled(!viewModel.canUndo)
                .accessibilityLabel("Undo last event")
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isShowingRoster = true
                } label: {
                    Image(systemName: "person.3.fill")
                }
                .accessibilityLabel("Team rosters")
            }
        }
        .fullScreenCover(isPresented: $isShowingLandscapeBoard) {
            BroadcastLandscapeView(
                viewModel: viewModel,
                onClose: { isShowingLandscapeBoard = false },
                onEvent: handleTap
            )
        }
        .confirmationDialog(
            "Who was involved?",
            isPresented: Binding(
                get: { pendingEvent != nil },
                set: { isPresented in if !isPresented { pendingEvent = nil } }
            ),
            titleVisibility: .visible
        ) {
            if let pendingEvent {
                ForEach(viewModel.players(on: pendingEvent.team)) { player in
                    Button(player.name) {
                        Task { await viewModel.logEvent(type: pendingEvent.type, team: pendingEvent.team, player: player) }
                        self.pendingEvent = nil
                    }
                }
                Button("No player") {
                    Task { await viewModel.logEvent(type: pendingEvent.type, team: pendingEvent.team, player: nil) }
                    self.pendingEvent = nil
                }
                Button("Cancel", role: .cancel) { self.pendingEvent = nil }
            }
        }
        .sheet(isPresented: $isShowingRoster) {
            PlayerRosterView(viewModel: viewModel)
        }
        .sheet(item: $reportFile) { file in
            ReportPreviewView(fileURL: file.url)
        }
        .alert(
            "Match complete. Generate a stats report?",
            isPresented: $viewModel.showFinishPrompt
        ) {
            Button("Generate") {
                Task {
                    if let url = await viewModel.generateReport() {
                        reportFile = ReportFile(url: url)
                    }
                }
            }
            Button("Later", role: .cancel) {}
        }
        .alert(
            "Error",
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { isPresented in if !isPresented { viewModel.errorMessage = nil } }
            )
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .task {
            await viewModel.onAppear()
        }
        .onDisappear {
            viewModel.onDisappear()
        }
    }

    private func handleTap(type: MatchEventType, team: MatchTeamSide) {
        let roster = viewModel.players(on: team)
        if roster.isEmpty {
            Task { await viewModel.logEvent(type: type, team: team, player: nil) }
        } else {
            pendingEvent = PendingEvent(type: type, team: team)
        }
    }
}

private struct PendingEvent: Identifiable {
    let id = UUID()
    let type: MatchEventType
    let team: MatchTeamSide
}

private struct ReportFile: Identifiable {
    let id = UUID()
    let url: URL
}

#Preview {
    NavigationStack {
        MatchSessionView(
            dependencies: PreviewSupport.dependencies,
            match: Match(homeTeamName: "Falcons", awayTeamName: "Dolphins", sport: .soccer)
        )
    }
}
