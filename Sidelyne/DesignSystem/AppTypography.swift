import SwiftUI

/// Condensed sport-display typography tokens, per the broadcast-dark-sport visual direction.
enum AppTypography {
    static func scoreDigits(size: CGFloat = 56) -> Font {
        .system(size: size, weight: .black, design: .rounded).monospacedDigit()
    }

    static func clockDigits(size: CGFloat = 20) -> Font {
        .system(size: size, weight: .bold, design: .rounded).monospacedDigit()
    }

    static let largeTitle = Font.system(.largeTitle, design: .rounded).weight(.black)
    static let title = Font.system(.title2, design: .rounded).weight(.bold)
    static let headline = Font.system(.headline, design: .rounded)
    static let body = Font.system(.body, design: .rounded)
    static let caption = Font.system(.caption, design: .rounded).weight(.semibold)
}
