import XCTest
@testable import Hourwell

final class ComputeArcLinksUseCaseTests: XCTestCase {
    private let subject = ComputeArcLinksUseCase()

    func test_givenSignalWithinSixHours_whenComputingLinks_thenLinkIsCreated() {
        let intake = DialFixtures.breakfast()
        let signal = DialFixtures.bloating()
        let links = subject(intakes: [intake], signals: [signal])
        XCTAssertEqual(links.count, 1)
        XCTAssertEqual(links[0].intakeID, intake.id)
        XCTAssertEqual(links[0].signalID, signal.id)
    }

    func test_givenSignalAfterSixHours_whenComputingLinks_thenNoLink() {
        let intake = Intake(kind: .lunch, recordedAt: Date(timeIntervalSince1970: 0))
        let signal = Signal(kind: .pain, severity: 3, recordedAt: Date(timeIntervalSince1970: 25_000))
        let links = subject(intakes: [intake], signals: [signal])
        XCTAssertTrue(links.isEmpty)
    }

    func test_givenSignalBeforeIntake_whenComputingLinks_thenNoLink() {
        let intake = Intake(kind: .lunch, recordedAt: Date(timeIntervalSince1970: 10_000))
        let signal = Signal(kind: .pain, severity: 3, recordedAt: Date(timeIntervalSince1970: 5_000))
        let links = subject(intakes: [intake], signals: [signal])
        XCTAssertTrue(links.isEmpty)
    }
}
