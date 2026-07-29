import Foundation
import UserNotifications

/// Schedules follow-up reminders through UNUserNotificationCenter.
public final class HourwellNotificationScheduler: NotificationScheduling, @unchecked Sendable {
    private let center: UNUserNotificationCenter

    public init(center: UNUserNotificationCenter = .current()) {
        self.center = center
    }

    public func requestAuthorization() async -> Bool {
        do {
            return try await center.requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    public func scheduleFollowUp(after intake: Intake, delayHours: Int) async {
        let content = UNMutableNotificationContent()
        content.title = "Follow-up check"
        content.body = "How do you feel after \(intake.kind.label.lowercased())?"
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: TimeInterval(delayHours * 3600),
            repeats: false
        )
        let request = UNNotificationRequest(
            identifier: "followup-\(intake.id.uuidString)",
            content: content,
            trigger: trigger
        )
        try? await center.add(request)
    }

    public func cancelAll() async {
        center.removeAllPendingNotificationRequests()
    }
}
