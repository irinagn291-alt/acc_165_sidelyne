import SwiftUI

/// Shared high-contrast empty state used across the app's list screens.
struct EmptyStateView: View {
    let symbolName: String
    let title: String
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: symbolName)
                .font(.system(size: 44, weight: .bold))
                .foregroundStyle(AppColor.accent)

            Text(title)
                .font(AppTypography.title)
                .foregroundStyle(AppColor.text)
                .multilineTextAlignment(.center)

            Text(message)
                .font(AppTypography.body)
                .foregroundStyle(AppColor.text.opacity(0.7))
                .multilineTextAlignment(.center)

            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(.borderedProminent)
                    .tint(AppColor.accent)
                    .padding(.top, 4)
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    EmptyStateView(
        symbolName: "sportscourt.fill",
        title: "No matches yet",
        message: "Create teams and start the scoreboard.",
        actionTitle: "Create match",
        action: {}
    )
    .background(AppColor.background)
}
