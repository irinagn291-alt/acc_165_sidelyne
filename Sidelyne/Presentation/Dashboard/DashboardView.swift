import Charts
import SwiftUI

struct DashboardView: View {
    private enum Window: String, CaseIterable, Identifiable {
        case latest = "Latest"
        case season = "Season"
        var id: String { rawValue }
    }

    @State private var viewModel: DashboardViewModel
    @State private var selectedWindow = Window.season

    init(dependencies: AppDependencies) {
        _viewModel = State(initialValue: dependencies.makeDashboardViewModel())
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppColor.background.ignoresSafeArea()

                if viewModel.isLoading {
                    ProgressView()
                        .tint(AppColor.accent)
                } else if !viewModel.hasData {
                    EmptyStateView(
                        symbolName: "waveform.path.ecg",
                        title: "The board is waiting",
                        message: "Complete a match to unlock momentum, discipline, and player-impact signals.",
                        actionTitle: "Load Demo Feed",
                        action: { viewModel.isShowingDemoData = true }
                    )
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 22) {
                            controlStrip
                            momentumCard
                            heatStripCard
                            HStack(alignment: .top, spacing: 12) {
                                disciplineCard
                                periodSplitCard
                            }
                            impactCard
                            trendCard
                        }
                        .padding(16)
                    }
                }
            }
            .navigationTitle("Control Room")
            .task {
                await viewModel.load()
            }
        }
    }

    private var controlStrip: some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text("BROADCAST INTELLIGENCE")
                    .font(.caption2.weight(.black))
                    .foregroundStyle(AppColor.cyan)
                Text("\(viewModel.displayedAnalytics.matchCount) matches indexed")
                    .font(AppTypography.caption)
                    .foregroundStyle(AppColor.text.opacity(0.55))
            }
            Spacer()
            Picker("Period", selection: $selectedWindow) {
                ForEach(Window.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            .frame(width: 170)
        }
    }

    private var momentumCard: some View {
        analyticsCard("Momentum timeline", subtitle: "Home pressure above the line") {
            Chart(viewModel.displayedAnalytics.momentum) { point in
                AreaMark(
                    x: .value("Minute", point.minute),
                    y: .value("Momentum", point.value)
                )
                .foregroundStyle(
                    .linearGradient(
                        colors: [AppColor.cyan.opacity(0.55), AppColor.cyan.opacity(0.02)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                LineMark(
                    x: .value("Minute", point.minute),
                    y: .value("Momentum", point.value)
                )
                .foregroundStyle(AppColor.cyan)
                .lineStyle(StrokeStyle(lineWidth: 3))
            }
            .chartXAxisLabel("Match minute")
            .frame(height: 150)
        }
    }

    private var heatStripCard: some View {
        analyticsCard("Event heat strip", subtitle: "Ten-minute broadcast windows") {
            HStack(spacing: 5) {
                ForEach(viewModel.displayedAnalytics.eventHeat) { bucket in
                    VStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(AppColor.accent.opacity(0.18 + Double(bucket.eventCount) * 0.12))
                            .frame(height: 42)
                            .overlay {
                                Text("\(bucket.eventCount)")
                                    .font(.caption2.bold())
                                    .foregroundStyle(AppColor.text)
                            }
                        Text("\(bucket.startMinute)′")
                            .font(.system(size: 8, weight: .bold, design: .monospaced))
                            .foregroundStyle(AppColor.text.opacity(0.45))
                    }
                }
            }
        }
    }

    private var disciplineCard: some View {
        metricCard(
            title: "DISCIPLINE",
            value: "\(viewModel.displayedAnalytics.disciplineEvents)",
            detail: "fouls + cards",
            color: AppColor.accent
        )
    }

    private var periodSplitCard: some View {
        metricCard(
            title: "PERIOD SPLIT",
            value: "\(viewModel.displayedAnalytics.firstPeriodEvents) / \(viewModel.displayedAnalytics.laterPeriodEvents)",
            detail: "first / later",
            color: AppColor.cyan
        )
    }

    private var impactCard: some View {
        analyticsCard("Player impact", subtitle: "Weighted goals, discipline, and changes") {
            VStack(spacing: 12) {
                ForEach(Array(viewModel.displayedAnalytics.playerImpact.enumerated()), id: \.element.id) { index, player in
                    HStack {
                        Text(String(format: "%02d", index + 1))
                            .font(AppTypography.clockDigits(size: 14))
                            .foregroundStyle(AppColor.cyan)
                        Text(player.playerName)
                            .font(AppTypography.headline)
                            .foregroundStyle(AppColor.text)
                        Spacer()
                        Text(player.score.formatted(.number.sign(strategy: .always())))
                            .font(AppTypography.clockDigits(size: 17))
                            .foregroundStyle(player.score >= 0 ? AppColor.cyan : AppColor.accent)
                    }
                }
            }
        }
    }

    private var trendCard: some View {
        analyticsCard("Match-history trend", subtitle: "Score margin across completed fixtures") {
            Chart(viewModel.displayedAnalytics.trends) { point in
                LineMark(
                    x: .value("Date", point.date),
                    y: .value("Margin", point.scoreMargin)
                )
                .foregroundStyle(AppColor.accent)
                PointMark(
                    x: .value("Date", point.date),
                    y: .value("Margin", point.scoreMargin)
                )
                .foregroundStyle(AppColor.accent)
            }
            .frame(height: 110)
        }
    }

    private func analyticsCard<Content: View>(
        _ title: String,
        subtitle: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title.uppercased())
                .font(AppTypography.headline)
                .foregroundStyle(AppColor.text)
            Text(subtitle)
                .font(AppTypography.caption)
                .foregroundStyle(AppColor.text.opacity(0.5))
            content()
        }
        .padding(18)
        .background(AppColor.surface)
        .overlay(alignment: .leading) { Rectangle().fill(AppColor.cyan).frame(width: 2) }
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private func metricCard(title: String, value: String, detail: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption2.weight(.black))
                .foregroundStyle(color)
            Text(value)
                .font(AppTypography.scoreDigits(size: 28))
                .foregroundStyle(AppColor.text)
            Text(detail)
                .font(.caption2)
                .foregroundStyle(AppColor.text.opacity(0.45))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(AppColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

#Preview {
    DashboardView(dependencies: PreviewSupport.dependencies)
}
