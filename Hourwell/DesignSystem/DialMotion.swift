import Foundation
import SwiftUI

/// Hilfiker clock motion and linear arc drawing.
///
/// The second hand sweeps continuously for ``sweepDuration`` seconds, then
/// **pauses at 12** for ``pauseAtTwelve`` seconds while the minute hand steps.
/// There is no breathing / wellness pulse.
public enum DialMotion {
    /// Seconds per full revolution of the second hand (including pause).
    public static let secondHandPeriod: Double = 60
    /// Pause at 12 o'clock before the minute hand steps.
    public static let pauseAtTwelve: Double = 1.5
    /// Continuous sweep portion of each minute.
    public static var sweepDuration: Double { secondHandPeriod - pauseAtTwelve }

    /// Linear arc draw duration.
    public static func arcDraw(reduceMotion: Bool) -> Animation {
        reduceMotion ? .linear(duration: 0.2) : .linear(duration: 0.6)
    }

    /// Preferred TimelineView cadence for the second hand.
    public static func timelineInterval(reduceMotion: Bool) -> TimeInterval {
        reduceMotion ? 1.0 : 1.0 / 30.0
    }

    /// Second hand sweep; under Reduce Motion the hand jumps without easing.
    public static func secondHand(reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .linear(duration: timelineInterval(reduceMotion: false))
    }

    /// Minute hand step after the pause at twelve.
    public static func minuteStep(reduceMotion: Bool) -> Animation {
        reduceMotion ? .linear(duration: 0.1) : .easeOut(duration: 0.3)
    }

    /// Fractional seconds into the current minute, including nanoseconds.
    public static func fractionalSecond(at date: Date, calendar: Calendar = .current) -> Double {
        let components = calendar.dateComponents([.second, .nanosecond], from: date)
        let second = Double(components.second ?? 0)
        let nano = Double(components.nanosecond ?? 0) / 1_000_000_000
        return second + nano
    }

    /// Whether the second hand is paused at twelve.
    public static func isPausedAtTwelve(at date: Date, calendar: Calendar = .current) -> Bool {
        fractionalSecond(at: date, calendar: calendar) >= sweepDuration
    }

    /// Hilfiker second-hand angle: sweeps for ``sweepDuration``, then holds at 12.
    public static func hilfikerSecondAngle(at date: Date, calendar: Calendar = .current) -> Angle {
        let t = fractionalSecond(at: date, calendar: calendar)
        if t >= sweepDuration {
            return .degrees(0)
        }
        return .degrees((t / sweepDuration) * 360)
    }

    /// Minute hand angle; steps forward only during the pause at twelve.
    public static func minuteAngle(at date: Date, calendar: Calendar = .current) -> Angle {
        let components = calendar.dateComponents([.minute, .second, .nanosecond], from: date)
        let minute = Double(components.minute ?? 0)
        let second = fractionalSecond(at: date, calendar: calendar)
        let displayMinute = second >= sweepDuration
            ? (minute + 1).truncatingRemainder(dividingBy: 60)
            : minute
        return .degrees(displayMinute / 60 * 360)
    }

    /// Hour hand angle on a 12-hour face.
    public static func hourAngle(at date: Date, calendar: Calendar = .current) -> Angle {
        let components = calendar.dateComponents([.hour, .minute, .second], from: date)
        let hour = Double(components.hour ?? 0)
        let minute = Double(components.minute ?? 0)
        let second = fractionalSecond(at: date, calendar: calendar)
        let displayMinute = second >= sweepDuration ? minute + 1 : minute
        let totalMinutes = (hour.truncatingRemainder(dividingBy: 12)) * 60 + displayMinute
        return .degrees(totalMinutes / 720 * 360)
    }
}
