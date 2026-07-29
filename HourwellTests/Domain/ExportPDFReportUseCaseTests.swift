import XCTest
@testable import Hourwell

final class ExportPDFReportUseCaseTests: XCTestCase {
    func test_givenData_whenExporting_thenRendererReceivesReport() async throws {
        let intakeRepo = RecordingIntakeRepository([DialFixtures.breakfast()])
        let signalRepo = RecordingSignalRepository([DialFixtures.bloating()])
        let renderer = SpyReportRenderer()
        let buildDial = BuildDayDialUseCase(
            intakeRepository: intakeRepo,
            signalRepository: signalRepo
        )
        let buildTrends = BuildTrendSnapshotUseCase(
            intakeRepository: intakeRepo,
            signalRepository: signalRepo
        )
        let subject = ExportPDFReportUseCase(
            buildDial: buildDial,
            buildTrends: buildTrends,
            renderer: renderer
        )
        let data = try await subject(day: DialFixtures.breakfastTime)
        XCTAssertFalse(data.isEmpty)
        XCTAssertNotNil(renderer.lastReport)
        XCTAssertTrue(renderer.lastReport?.disclaimer.contains("not a medical device") ?? false)
    }
}
