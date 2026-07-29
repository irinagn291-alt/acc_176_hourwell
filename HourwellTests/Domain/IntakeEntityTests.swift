import XCTest
@testable import Hourwell

final class IntakeEntityTests: XCTestCase {
    func test_givenIntake_whenComputingDayFraction_thenValueIsInRange() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let noon = calendar.date(from: DateComponents(hour: 12, minute: 0, second: 0))!
        let intake = Intake(kind: .lunch, recordedAt: noon)
        let fraction = intake.dayFraction(calendar: calendar)
        XCTAssertEqual(fraction, 0.5, accuracy: 0.01)
    }

    func test_givenRetentionPresets_whenChecking_thenContains365() {
        XCTAssertTrue(RetentionPolicy.presets.contains(365))
    }

    func test_givenDisclaimer_whenReading_thenMentionsNotMedicalDevice() {
        XCTAssertTrue(DialDisclaimer.text.lowercased().contains("not a medical device"))
        XCTAssertTrue(DialDisclaimer.text.contains("HealthKit"))
    }
}
