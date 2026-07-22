import SwiftUI

struct MatchListView: View {
    let dependencies: AppDependencies

    @State private var viewModel: MatchListViewModel
    @State private var isShowingCreateMatch = false

    init(dependencies: AppDependencies) {
        self.dependencies = dependencies
        _viewModel = State(initialValue: dependencies.makeMatchListViewModel())
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppColor.background.ignoresSafeArea()

                if viewModel.matches.isEmpty && !viewModel.isLoading {
                    EmptyStateView(
                        symbolName: "sportscourt.fill",
                        title: "No matches yet",
                        message: "Create teams and start the scoreboard.",
                        actionTitle: "Create match",
                        action: { isShowingCreateMatch = true }
                    )
                } else {
                    List {
                        ForEach(viewModel.matches) { match in
                            NavigationLink(value: match) {
                                MatchRow(match: match)
                            }
                            .listRowBackground(AppColor.surface)
                        }
                        .onDelete { offsets in
                            for index in offsets {
                                let match = viewModel.matches[index]
                                Task { await viewModel.deleteMatch(match) }
                            }
                        }
                    }
                    .scrollContentBackground(.hidden)
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Sidelyne")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isShowingCreateMatch = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .navigationDestination(for: Match.self) { match in
                MatchSessionView(dependencies: dependencies, match: match)
            }
            .sheet(isPresented: $isShowingCreateMatch) {
                CreateMatchView(dependencies: dependencies) { _ in
                    Task { await viewModel.loadMatches() }
                }
            }
            .task {
                await viewModel.loadMatches()
            }
        }
    }
}

private struct MatchRow: View {
    let match: Match

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("\(match.homeTeamName) — \(match.awayTeamName)")
                    .font(AppTypography.headline)
                    .foregroundStyle(AppColor.text)
                Text("\(match.sport.displayName) · \(match.periodStatusLabel)")
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColor.text.opacity(0.6))
            }
            Spacer()
            Text("\(match.homeScore) : \(match.awayScore)")
                .font(AppTypography.clockDigits(size: 22))
                .foregroundStyle(AppColor.accent)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    MatchListView(dependencies: PreviewSupport.dependencies)
}
