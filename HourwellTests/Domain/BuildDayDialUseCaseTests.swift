import XCTest
@testable import Hourwell

final class BuildDayDialUseCaseTests: XCTestCase {
    func test_givenEntriesOnSameDay_whenBuildingDial_thenLinksAreIncluded() async throws {
        let intakeRepo = RecordingIntakeRepository([DialFixtures.breakfast()])
        let signalRepo = RecordingSignalRepository([DialFixtures.bloating()])
        let subject = BuildDayDialUseCase(
            intakeRepository: intakeRepo,
            signalRepository: signalRepo
        )
        let dial = try await subject(day: DialFixtures.breakfastTime)
        XCTAssertEqual(dial.intakes.count, 1)
        XCTAssertEqual(dial.signals.count, 1)
        XCTAssertFalse(dial.links.isEmpty)
    }
}
