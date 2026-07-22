import Charts
import SwiftUI

/// Goals-scored-vs-conceded comparison across all finished matches.
struct TeamComparisonChartView: View {
    let teamStatistics: [TeamStatistics]

    var body: some View {
        Chart(teamStatistics) { team in
            BarMark(
                x: .value("Goals", team.goalsScored),
                y: .value("Team", team.teamName)
            )
            .foregroundStyle(AppColor.accent)
            .annotation(position: .trailing) {
                Text("\(team.goalsScored)")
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
        .frame(height: CGFloat(teamStatistics.count) * 44 + 24)
    }
}

#Preview {
    var sokol = TeamStatistics(teamName: "Falcons")
    sokol.accumulate(goalsScored: 4, goalsConceded: 1)
    var delfin = TeamStatistics(teamName: "Dolphins")
    delfin.accumulate(goalsScored: 1, goalsConceded: 4)

    return TeamComparisonChartView(teamStatistics: [sokol, delfin])
        .padding()
        .background(AppColor.background)
}
