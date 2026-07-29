import Foundation

/// Produces a PDF report for a day.
public struct ExportPDFReportUseCase: Sendable {
    private let buildDial: BuildDayDialUseCase
    private let buildTrends: BuildTrendSnapshotUseCase
    private let renderer: DiaryReportRendering

    public init(
        buildDial: BuildDayDialUseCase,
        buildTrends: BuildTrendSnapshotUseCase,
        renderer: DiaryReportRendering
    ) {
        self.buildDial = buildDial
        self.buildTrends = buildTrends
        self.renderer = renderer
    }

    /// Renders a PDF for the given day including a 7-day trend window.
    public func callAsFunction(day: Date, calendar: Calendar = .current) async throws -> Data {
        let dial = try await buildDial(day: day, calendar: calendar)
        let weekStart = calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: day)) ?? day
        let trends = try await buildTrends(from: weekStart, to: day, calendar: calendar)
        let report = DiaryReport(
            day: day,
            dial: dial,
            trends: trends,
            disclaimer: DialDisclaimer.text
        )
        return try renderer.renderPDF(report)
    }
}
