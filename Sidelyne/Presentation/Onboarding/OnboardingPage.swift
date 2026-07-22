import Foundation

/// Which mock UI a quick-tour page illustrates behind its tooltip.
enum OnboardingMockupKind {
    case teamSetup
    case eventButtons
    case pdfReport
}

struct OnboardingPage: Identifiable {
    let id: Int
    let title: String
    let message: String
    let ctaTitle: String
    let mockup: OnboardingMockupKind
}
