import XCTest
@testable import Hourwell

/// Guards Hilfiker timing: continuous sweep, pause at 12, then minute step.
final class DialMotionTests: XCTestCase {
    private var calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }()

    func test_givenConstants_whenReadingPeriod_thenPausePlusSweepEqualsMinute() {
        // Given / When / Then
        XCTAssertEqual(DialMotion.pauseAtTwelve, 1.5, accuracy: 0.0001)
        XCTAssertEqual(DialMotion.secondHandPeriod, 60, accuracy: 0.0001)
        XCTAssertEqual(
            DialMotion.sweepDuration + DialMotion.pauseAtTwelve,
            DialMotion.secondHandPeriod,
            accuracy: 0.0001
        )
        XCTAssertEqual(DialMotion.sweepDuration, 58.5, accuracy: 0.0001)
    }

    func test_givenStartOfMinute_whenComputingSecondAngle_thenAtTwelve() {
        // Given
        let date = calendar.date(from: DateComponents(hour: 12, minute: 0, second: 0))!

        // When
        let angle = DialMotion.hilfikerSecondAngle(at: date, calendar: calendar)

        // Then
        XCTAssertEqual(angle.degrees, 0, accuracy: 0.1)
        XCTAssertFalse(DialMotion.isPausedAtTwelve(at: date, calendar: calendar))
    }

    func test_givenMidSweep_whenComputingSecondAngle_thenProportionalToSweepDuration() {
        // Given: halfway through the sweep window
        let halfSweep = Int(DialMotion.sweepDuration / 2)
        let date = calendar.date(from: DateComponents(hour: 12, minute: 0, second: halfSweep))!

        // When
        let angle = DialMotion.hilfikerSecondAngle(at: date, calendar: calendar)
        let expected = (Double(halfSweep) / DialMotion.sweepDuration) * 360

        // Then
        XCTAssertEqual(angle.degrees, expected, accuracy: 1.0)
        XCTAssertFalse(DialMotion.isPausedAtTwelve(at: date, calendar: calendar))
    }

    func test_givenPauseWindow_whenComputingSecondAngle_thenHeldAtTwelve() {
        // Given: inside the pause at the end of the minute
        let pauseSecond = Int(ceil(DialMotion.sweepDuration))
        let date = calendar.date(from: DateComponents(hour: 12, minute: 0, second: pauseSecond))!

        // When
        let angle = DialMotion.hilfikerSecondAngle(at: date, calendar: calendar)

        // Then
        XCTAssertTrue(DialMotion.isPausedAtTwelve(at: date, calendar: calendar))
        XCTAssertEqual(angle.degrees, 0, accuracy: 0.1)
    }

    func test_givenPauseWindow_whenReadingMinuteAngle_thenMinuteHasStepped() {
        // Given: minute 4, inside pause → display minute 5
        let pauseSecond = Int(ceil(DialMotion.sweepDuration))
        let duringPause = calendar.date(
            from: DateComponents(hour: 12, minute: 4, second: pauseSecond)
        )!
        let duringSweep = calendar.date(
            from: DateComponents(hour: 12, minute: 4, second: 10)
        )!

        // When
        let pausedMinute = DialMotion.minuteAngle(at: duringPause, calendar: calendar)
        let sweepingMinute = DialMotion.minuteAngle(at: duringSweep, calendar: calendar)

        // Then
        XCTAssertEqual(sweepingMinute.degrees, 4.0 / 60 * 360, accuracy: 0.5)
        XCTAssertEqual(pausedMinute.degrees, 5.0 / 60 * 360, accuracy: 0.5)
    }

    func test_givenReduceMotion_whenAskingSecondHandAnimation_thenNil() {
        // Given / When / Then
        XCTAssertNil(DialMotion.secondHand(reduceMotion: true))
        XCTAssertNotNil(DialMotion.secondHand(reduceMotion: false))
        XCTAssertEqual(DialMotion.timelineInterval(reduceMotion: true), 1.0, accuracy: 0.001)
        XCTAssertLessThan(DialMotion.timelineInterval(reduceMotion: false), 0.1)
    }

    func test_givenReduceMotionArcDraw_thenAnimationExists() {
        // Given / When
        let reduced = DialMotion.arcDraw(reduceMotion: true)
        let full = DialMotion.arcDraw(reduceMotion: false)

        // Then
        XCTAssertNotNil(reduced)
        XCTAssertNotNil(full)
    }
}
