import Foundation

/// Prunes entries older than the retention policy allows.
public struct ApplyRetentionPolicyUseCase: Sendable {
    private let intakeRepository: IntakeRepository
    private let signalRepository: SignalRepository
    private let settings: SettingsStore

    public init(
        intakeRepository: IntakeRepository,
        signalRepository: SignalRepository,
        settings: SettingsStore
    ) {
        self.intakeRepository = intakeRepository
        self.signalRepository = signalRepository
        self.settings = settings
    }

    /// Deletes entries before the cutoff and returns how many were removed.
    @discardableResult
    public func callAsFunction(now: Date = Date(), calendar: Calendar = .current) async throws -> Int {
        let prefs = await settings.load()
        guard let cutoff = calendar.date(byAdding: .day, value: -prefs.retention.keepDays, to: now) else {
            return 0
        }
        let intakesRemoved = try await intakeRepository.deleteBefore(cutoff)
        let signalsRemoved = try await signalRepository.deleteBefore(cutoff)
        return intakesRemoved + signalsRemoved
    }
}
