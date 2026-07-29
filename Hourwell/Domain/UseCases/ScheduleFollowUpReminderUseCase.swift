import Foundation

/// Schedules a follow-up reminder after logging an intake.
public struct ScheduleFollowUpReminderUseCase: Sendable {
    private let settings: SettingsStore
    private let scheduler: NotificationScheduling

    public init(settings: SettingsStore, scheduler: NotificationScheduling) {
        self.settings = settings
        self.scheduler = scheduler
    }

    /// Schedules a reminder when enabled in preferences.
    public func callAsFunction(after intake: Intake) async {
        let prefs = await settings.load()
        guard prefs.followUpReminderEnabled else { return }
        await scheduler.scheduleFollowUp(after: intake, delayHours: prefs.followUpDelayHours)
    }
}
