import SwiftUI

/// A speech-bubble callout with a downward pointer, used by the quick-tour
/// onboarding tooltips.
struct TooltipBubble: View {
    let title: String
    let message: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(AppTypography.title)
                .foregroundStyle(AppColor.text)
            Text(message)
                .font(AppTypography.body)
                .foregroundStyle(AppColor.text.opacity(0.75))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(
            TooltipBubbleShape(cornerRadius: AppMetrics.cornerRadius)
                .fill(AppColor.surface)
        )
    }
}

private struct TooltipBubbleShape: Shape {
    let cornerRadius: CGFloat
    private let pointerHeight: CGFloat = 12
    private let pointerWidth: CGFloat = 20

    func path(in rect: CGRect) -> Path {
        let bodyRect = CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: rect.height - pointerHeight)
        var path = Path(roundedRect: bodyRect, cornerRadius: cornerRadius)

        let pointerMidX = bodyRect.minX + 32
        path.move(to: CGPoint(x: pointerMidX - pointerWidth / 2, y: bodyRect.maxY))
        path.addLine(to: CGPoint(x: pointerMidX, y: rect.maxY))
        path.addLine(to: CGPoint(x: pointerMidX + pointerWidth / 2, y: bodyRect.maxY))
        path.closeSubpath()
        return path
    }
}

#Preview {
    TooltipBubble(title: "Create a match", message: "Name both teams and the scoreboard is ready to go live.")
        .padding()
        .background(AppColor.background)
}
