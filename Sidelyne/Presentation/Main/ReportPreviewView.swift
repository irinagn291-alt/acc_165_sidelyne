import SwiftUI

/// Post-match PDF report preview with a share sheet, per the spec's
/// Post-match PDF report hook for staff.
struct ReportPreviewView: View {
    let fileURL: URL

    var body: some View {
        NavigationStack {
            PDFKitView(url: fileURL)
                .background(Color.white)
                .navigationTitle("Match report")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        ShareLink(item: fileURL)
                    }
                }
        }
    }
}
