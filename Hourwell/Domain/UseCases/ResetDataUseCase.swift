import Foundation

/// Wipes all diary data and resets preferences to defaults.
public struct ResetDataUseCase: Sendable {
    private let intakeRepository: IntakeRepository
    private let signalRepository: SignalRepository
    private let settings: SettingsStore
    private let scheduler: NotificationScheduling

    public init(
        intakeRepository: IntakeRepository,
        signalRepository: SignalRepository,
        settings: SettingsStore,
        scheduler: NotificationScheduling
    ) {
        self.intakeRepository = intakeRepository
        self.signalRepository = signalRepository
        self.settings = settings
        self.scheduler = scheduler
    }

    /// Removes every entry and resets onboarding.
    public func callAsFunction() async throws {
        let intakes = try await intakeRepository.fetchAll()
        for intake in intakes {
            try await intakeRepository.delete(id: intake.id)
        }
        let signals = try await signalRepository.fetchAll()
        for signal in signals {
            try await signalRepository.delete(id: signal.id)
        }
        await settings.save(.fresh)
        await scheduler.cancelAll()
    }
}
