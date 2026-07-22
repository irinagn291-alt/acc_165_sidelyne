import SwiftUI

/// Sheet for managing each team's roster, enabling per-player stat attribution.
struct PlayerRosterView: View {
    @Environment(\.dismiss) private var dismiss
    let viewModel: ScoreboardViewModel

    @State private var newHomePlayerName = ""
    @State private var newAwayPlayerName = ""

    var body: some View {
        NavigationStack {
            Form {
                rosterSection(title: viewModel.match.homeTeamName, side: .home, newName: $newHomePlayerName)
                rosterSection(title: viewModel.match.awayTeamName, side: .away, newName: $newAwayPlayerName)
            }
            .navigationTitle("Roster")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func rosterSection(title: String, side: MatchTeamSide, newName: Binding<String>) -> some View {
        Section(title) {
            ForEach(viewModel.players(on: side)) { player in
                Text(player.name)
            }
            HStack {
                TextField("Player name", text: newName)
                Button("Add") {
                    Task {
                        await viewModel.addPlayer(name: newName.wrappedValue, team: side)
                        newName.wrappedValue = ""
                    }
                }
                .disabled(newName.wrappedValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
    }
}
