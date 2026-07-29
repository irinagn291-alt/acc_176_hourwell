import Foundation
import Observation

@Observable
@MainActor
final class ReportPreviewViewModel {
    var day: Date = Date()
    private(set) var pdfData: Data?
    private(set) var isGenerating = false
    private(set) var statusMessage: String?

    private let exportPDF: ExportPDFReportUseCase

    init(exportPDF: ExportPDFReportUseCase) {
        self.exportPDF = exportPDF
    }

    func generate() async {
        isGenerating = true
        statusMessage = nil
        do {
            pdfData = try await exportPDF(day: day)
            statusMessage = "Report ready to share."
        } catch {
            pdfData = nil
            statusMessage = error.localizedDescription
        }
        isGenerating = false
    }
}
