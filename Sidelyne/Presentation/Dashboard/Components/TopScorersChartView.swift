import Charts
import SwiftUI

/// Horizontal bar chart of top goal scorers across all matches.
struct TopScorersChartView: View {
    let topScorers: [PlayerStatistics]

    var body: some View {
        Chart(topScorers) { statistic in
            BarMark(
                x: .value("Goals", statistic.goals),
                y: .value("Player", statistic.player.name)
            )
            .foregroundStyle(AppColor.primary)
            .annotation(position: .trailing) {
                Text("\(statistic.goals)")
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColor.text.opacity(0.7))
            }
        }
        .chartXAxis {
            AxisMarks { _ in
                AxisGridLine().foregroundStyle(AppColor.secondary.opacity(0.4))
                AxisValueLabel().foregroundStyle(AppColor.text.opacity(0.6))
            }
        }
        .chartYAxis {
            AxisMarks { _ in
                AxisValueLabel().foregroundStyle(AppColor.text)
            }
        }
        .frame(height: CGFloat(topScorers.count) * 36 + 24)
    }
}

#Preview {
    let players = [
        PlayerStatistics(player: Player(matchID: UUID(), name: "Rivera", team: .home), goals: 5),
        PlayerStatistics(player: Player(matchID: UUID(), name: "Nguyen", team: .away), goals: 3),
    ]
    return TopScorersChartView(topScorers: players)
        .padding()
        .background(AppColor.background)
}
