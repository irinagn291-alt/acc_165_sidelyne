import Foundation

/// Sport-type template that drives period count and terminology across the app.
enum SportType: String, Codable, CaseIterable, Identifiable, Sendable {
    case soccer
    case futsal
    case basketball
    case hockey
    case handball

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .soccer: return "Soccer"
        case .futsal: return "Futsal"
        case .basketball: return "Basketball"
        case .hockey: return "Hockey"
        case .handball: return "Handball"
        }
    }

    var symbolName: String {
        switch self {
        case .soccer, .futsal: return "soccerball"
        case .basketball: return "basketball.fill"
        case .hockey: return "hockey.puck.fill"
        case .handball: return "figure.handball"
        }
    }

    /// Number of playing periods (halves/quarters/periods) for this sport.
    var periodCount: Int {
        switch self {
        case .soccer, .futsal, .handball: return 2
        case .basketball: return 4
        case .hockey: return 3
        }
    }

    var periodNoun: String {
        switch self {
        case .soccer, .futsal, .handball: return "half"
        case .basketball: return "quarter"
        case .hockey: return "period"
        }
    }

    /// Human-readable label for a zero-based period index, e.g. "1st half".
    func periodLabel(forIndex index: Int) -> String {
        let number = index + 1
        return "\(number)\(Self.ordinal(number)) \(periodNoun)"
    }

    private static func ordinal(_ number: Int) -> String {
        let tens = number % 100
        if (11...13).contains(tens) { return "th" }
        switch number % 10 {
        case 1: return "st"
        case 2: return "nd"
        case 3: return "rd"
        default: return "th"
        }
    }
}
