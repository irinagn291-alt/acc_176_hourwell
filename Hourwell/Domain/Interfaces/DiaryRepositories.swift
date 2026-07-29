import Foundation

/// Storage for food intakes.
public protocol IntakeRepository: Sendable {
    func fetchAll() async throws -> [Intake]
    func fetch(id: UUID) async throws -> Intake?
    func fetch(on day: Date, calendar: Calendar) async throws -> [Intake]
    func fetch(from start: Date, to end: Date) async throws -> [Intake]
    func save(_ intake: Intake) async throws
    func delete(id: UUID) async throws
    func deleteBefore(_ date: Date) async throws -> Int
}

/// Storage for bodily signals.
public protocol SignalRepository: Sendable {
    func fetchAll() async throws -> [Signal]
    func fetch(id: UUID) async throws -> Signal?
    func fetch(on day: Date, calendar: Calendar) async throws -> [Signal]
    func fetch(from start: Date, to end: Date) async throws -> [Signal]
    func save(_ signal: Signal) async throws
    func delete(id: UUID) async throws
    func deleteBefore(_ date: Date) async throws -> Int
}

/// User preferences and onboarding state.
public protocol SettingsStore: Sendable {
    func load() async -> DialPreferences
    func save(_ preferences: DialPreferences) async
}

/// Renders a diary report as PDF bytes.
public protocol DiaryReportRendering: Sendable {
    func renderPDF(_ report: DiaryReport) throws -> Data
}

/// Schedules local follow-up reminders.
public protocol NotificationScheduling: Sendable {
    func requestAuthorization() async -> Bool
    func scheduleFollowUp(after intake: Intake, delayHours: Int) async
    func cancelAll() async
}

/// A report payload for PDF export.
public struct DiaryReport: Sendable, Hashable {
    public let day: Date
    public let dial: DayDial
    public let trends: TrendSnapshot
    public let disclaimer: String

    public init(day: Date, dial: DayDial, trends: TrendSnapshot, disclaimer: String) {
        self.day = day
        self.dial = dial
        self.trends = trends
        self.disclaimer = disclaimer
    }
}

/// Fixed disclaimer text required by the product spec.
public enum DialDisclaimer {
    public static let text =
        "Hourwell is not a medical device and does not provide medical advice. " +
        "It does not use HealthKit or connect to health records. " +
        "Correlations shown are observational only — consult a qualified professional for diagnosis or treatment."
}
