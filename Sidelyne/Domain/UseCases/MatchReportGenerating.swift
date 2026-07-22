import Foundation

/// Output port for rendering a post-match statistics report (e.g. to PDF).
/// Implemented in the Data layer so the domain stays free of PDFKit/UIKit.
protocol MatchReportGenerating: Sendable {
    func generateReport(match: Match, events: [MatchEvent], players: [PlayerStatistics]) async throws -> URL
}
