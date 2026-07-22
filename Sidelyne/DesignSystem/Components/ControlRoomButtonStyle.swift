import SwiftUI

struct ControlRoomButtonStyle: ButtonStyle {
    var color = AppColor.accent

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppTypography.headline)
            .foregroundStyle(Color.black)
            .padding(.horizontal, 18)
            .padding(.vertical, 15)
            .background(color.opacity(configuration.isPressed ? 0.72 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}
