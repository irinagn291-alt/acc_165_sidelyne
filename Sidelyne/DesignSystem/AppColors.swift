import SwiftUI

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "#", with: "")
        var rgb: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&rgb)
        let r = Double((rgb & 0xFF0000) >> 16) / 255
        let g = Double((rgb & 0x00FF00) >> 8) / 255
        let b = Double(rgb & 0x0000FF) / 255
        self.init(red: r, green: g, blue: b)
    }
}

/// Design tokens for Sidelyne, sourced from the concept's Visual Direction spec.
enum AppColor {
    static let primary = Color(hex: "#081018")
    static let secondary = Color(hex: "#344654")
    static let accent = Color(hex: "#FF6A00")
    static let cyan = Color(hex: "#19E6E6")
    static let background = Color(hex: "#050A0F")
    static let surface = Color(hex: "#111C25")
    static let text = Color(hex: "#F4FAFC")
}

enum AppMotion {
    static let lowerThird = Animation.snappy(duration: 0.42)
    static let signalPulse = Animation.easeInOut(duration: 0.7).repeatForever(autoreverses: true)
}
