import XCTest
@testable import Hourwell

final class BuildTrendSnapshotUseCaseTests: XCTestCase {
    func test_givenWeekOfData_whenBuildingTrends_thenDailyCountsArePopulated() async throws {
        let intakeRepo = RecordingIntakeRepository([DialFixtures.breakfast()])
        let signalRepo = RecordingSignalRepository([DialFixtures.bloating()])
        let subject = BuildTrendSnapshotUseCase(
            intakeRepository: intakeRepo,
            signalRepository: signalRepo
        )
        let start = Date(timeIntervalSince1970: 0)
        let end = Date(timeIntervalSince1970: 604_800)
        let snapshot = try await subject(from: start, to: end)
        XCTAssertEqual(snapshot.dailyCounts.count, 8)
    }
}
