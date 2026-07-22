import Foundation
import PDFKit
import UIKit

/// Renders the post-match statistics report as a single-page PDF for
/// parents/staff, using PDFKit/UIGraphicsPDFRenderer.
final class PDFMatchReportGenerator: MatchReportGenerating, @unchecked Sendable {
    private let pageSize = CGSize(width: 612, height: 792)
    private let margin: CGFloat = 36

    func generateReport(match: Match, events: [MatchEvent], players: [PlayerStatistics]) async throws -> URL {
        let data = renderPDFData(match: match, events: events, players: players)
        let fileName = "Sidelyne-\(match.homeTeamName)-vs-\(match.awayTeamName).pdf"
            .replacingOccurrences(of: " ", with: "_")
        let fileURL = URL.temporaryDirectory.appending(path: fileName)
        try data.write(to: fileURL, options: .atomic)
        return fileURL
    }

    private func renderPDFData(match: Match, events: [MatchEvent], players: [PlayerStatistics]) -> Data {
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = [kCGPDFContextCreator as String: "Sidelyne"]
        let bounds = CGRect(origin: .zero, size: pageSize)
        let renderer = UIGraphicsPDFRenderer(bounds: bounds, format: format)

        return renderer.pdfData { context in
            context.beginPage()
            var cursorY = margin
            drawHeader(match: match, in: bounds, cursorY: &cursorY)
            drawEventsSection(match: match, events: events, in: bounds, cursorY: &cursorY)
            drawPlayersSection(players: players, in: bounds, cursorY: &cursorY)
        }
    }

    private func drawHeader(match: Match, in bounds: CGRect, cursorY: inout CGFloat) {
        let scoreLine = "\(match.homeTeamName)  \(match.homeScore) : \(match.awayScore)  \(match.awayTeamName)"
        scoreLine.draw(
            at: CGPoint(x: margin, y: cursorY),
            withAttributes: [.font: UIFont.boldSystemFont(ofSize: 24)]
        )
        cursorY += 36

        let subtitle = "Match report · \(match.sport.displayName) · \(DateFormatter.sidelyneReportDate.string(from: match.createdAt))"
        subtitle.draw(
            at: CGPoint(x: margin, y: cursorY),
            withAttributes: [.font: UIFont.systemFont(ofSize: 12), .foregroundColor: UIColor.darkGray]
        )
        cursorY += 20

        "Status: \(match.periodStatusLabel)".draw(
            at: CGPoint(x: margin, y: cursorY),
            withAttributes: [.font: UIFont.systemFont(ofSize: 12), .foregroundColor: UIColor.darkGray]
        )
        cursorY += 28
    }

    private func drawEventsSection(match: Match, events: [MatchEvent], in bounds: CGRect, cursorY: inout CGFloat) {
        "Match events".draw(
            at: CGPoint(x: margin, y: cursorY),
            withAttributes: [.font: UIFont.boldSystemFont(ofSize: 16)]
        )
        cursorY += 22

        let bodyAttributes: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 12)]
        let sortedEvents = events.sorted { $0.minute < $1.minute }
        guard !sortedEvents.isEmpty else {
            "No events recorded.".draw(at: CGPoint(x: margin, y: cursorY), withAttributes: bodyAttributes)
            cursorY += 24
            return
        }

        for event in sortedEvents {
            guard cursorY < bounds.height - margin - 18 else { break }
            let teamName = match.name(for: event.team)
            let playerSuffix = event.playerName.map { " (\($0))" } ?? ""
            let line = "\(event.minute)′ — \(event.type.label) — \(teamName)\(playerSuffix)"
            line.draw(at: CGPoint(x: margin, y: cursorY), withAttributes: bodyAttributes)
            cursorY += 16
        }
        cursorY += 16
    }

    private func drawPlayersSection(players: [PlayerStatistics], in bounds: CGRect, cursorY: inout CGFloat) {
        guard !players.isEmpty, cursorY < bounds.height - margin - 40 else { return }

        "Player statistics".draw(
            at: CGPoint(x: margin, y: cursorY),
            withAttributes: [.font: UIFont.boldSystemFont(ofSize: 16)]
        )
        cursorY += 22

        let bodyAttributes: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 12)]
        for stat in players.sorted(by: { $0.goals > $1.goals }) {
            guard cursorY < bounds.height - margin - 18 else { break }
            let line = "\(stat.player.name) — goals: \(stat.goals), YC: \(stat.yellowCards), RC: \(stat.redCards), fouls: \(stat.fouls), min: \(stat.player.minutesPlayed)"
            line.draw(at: CGPoint(x: margin, y: cursorY), withAttributes: bodyAttributes)
            cursorY += 16
        }
    }
}
