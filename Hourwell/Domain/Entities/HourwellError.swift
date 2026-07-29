import Foundation

/// Domain errors for Hourwell.
public enum HourwellError: Error, Equatable, Sendable {
    case storeFailure(String)
    case intakeNotFound(UUID)
    case signalNotFound(UUID)
    case blankNote
    case invalidSeverity
    case onboardingIncomplete
}
