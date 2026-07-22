import SwiftUI

/// Stylized faux-UI illustration shown behind each onboarding tooltip.
struct OnboardingMockupView: View {
    let kind: OnboardingMockupKind

    var body: some View {
        Group {
            switch kind {
            case .teamSetup: teamSetupMockup
            case .eventButtons: eventButtonsMockup
            case .pdfReport: pdfReportMockup
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 260)
        .background(
            RoundedRectangle(cornerRadius: AppMetrics.cornerRadius)
                .fill(AppColor.surface)
        )
    }

    private var teamSetupMockup: some View {
        HStack(spacing: 20) {
            teamChip(name: "Home")
            Text("vs")
                .font(AppTypography.headline)
                .foregroundStyle(AppColor.text.opacity(0.5))
            teamChip(name: "Away")
        }
    }

    private func teamChip(name: String) -> some View {
        VStack(spacing: 8) {
            Circle()
                .fill(AppColor.primary)
                .frame(width: 56, height: 56)
                .overlay(Image(systemName: "shield.fill").foregroundStyle(AppColor.accent))
            Text(name)
                .font(AppTypography.caption)
                .foregroundStyle(AppColor.text)
        }
    }

    private var eventButtonsMockup: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            mockButton(title: "+ Goal", symbol: "sportscourt.fill")
            mockButton(title: "Foul", symbol: "exclamationmark.triangle.fill")
            mockButton(title: "YC", symbol: "rectangle.portrait.fill")
            mockButton(title: "Sub", symbol: "arrow.left.arrow.right")
        }
        .padding(24)
    }

    private func mockButton(title: String, symbol: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: symbol)
                .font(.title2)
            Text(title)
                .font(AppTypography.caption)
        }
        .foregroundStyle(AppColor.text)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: AppMetrics.cornerRadius)
                .fill(AppColor.accent.opacity(0.85))
        )
    }

    private var pdfReportMockup: some View {
        VStack(spacing: 10) {
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.white)
                    .frame(width: 130, height: 168)
                    .overlay(alignment: .topLeading) {
                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(0..<6, id: \.self) { index in
                                Rectangle()
                                    .fill(Color.black.opacity(index == 0 ? 0.7 : 0.2))
                                    .frame(width: index == 0 ? 70 : 96, height: index == 0 ? 10 : 6)
                            }
                        }
                        .padding(14)
                    }
                Text("PDF")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(AppColor.accent, in: RoundedRectangle(cornerRadius: 4))
                    .offset(x: -8, y: 8)
            }
        }
    }
}

#Preview {
    OnboardingMockupView(kind: .eventButtons)
        .padding()
        .background(AppColor.background)
}
