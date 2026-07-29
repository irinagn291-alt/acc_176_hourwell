import Foundation
import Observation

@Observable
@MainActor
final class FollowUpReminderViewModel {
    private(set) var preferences = DialPreferences.fresh
    private(set) var statusMessage: String?

    private let loadPreferences: LoadPreferencesUseCase
    private let savePreferences: SavePreferencesUseCase
    private let notificationScheduler: NotificationScheduling

    init(
        loadPreferences: LoadPreferencesUseCase,
        savePreferences: SavePreferencesUseCase,
        notificationScheduler: NotificationScheduling
    ) {
        self.loadPreferences = loadPreferences
        self.savePreferences = savePreferences
        self.notificationScheduler = notificationScheduler
    }

    func load() async {
        preferences = await loadPreferences()
    }

    func setEnabled(_ enabled: Bool) async {
        preferences.followUpReminderEnabled = enabled
        if enabled {
            let ok = await notificationScheduler.requestAuthorization()
            if !ok {
                preferences.followUpReminderEnabled = false
                statusMessage = "Notifications were not authorized."
            } else {
                statusMessage = "Follow-up reminders enabled."
            }
        } else {
            statusMessage = "Follow-up reminders off."
        }
        await savePreferences(preferences)
    }

    func setDelayHours(_ hours: Int) async {
        preferences.followUpDelayHours = max(1, min(12, hours))
        await savePreferences(preferences)
        statusMessage = "Delay set to \(preferences.followUpDelayHours)h."
    }
}
