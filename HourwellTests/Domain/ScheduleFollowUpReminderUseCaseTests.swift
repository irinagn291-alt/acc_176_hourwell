import XCTest
@testable import Hourwell

final class ScheduleFollowUpReminderUseCaseTests: XCTestCase {
    func test_givenRemindersEnabled_whenScheduling_thenSchedulerIsCalled() async {
        var prefs = DialPreferences.fresh
        prefs.followUpReminderEnabled = true
        let store = MemorySettingsStore(prefs)
        let scheduler = SpyNotificationScheduler()
        let subject = ScheduleFollowUpReminderUseCase(settings: store, scheduler: scheduler)
        await subject(after: DialFixtures.breakfast())
        XCTAssertEqual(scheduler.scheduledCount, 1)
    }

    func test_givenRemindersDisabled_whenScheduling_thenNothingHappens() async {
        let store = MemorySettingsStore()
        let scheduler = SpyNotificationScheduler()
        let subject = ScheduleFollowUpReminderUseCase(settings: store, scheduler: scheduler)
        await subject(after: DialFixtures.breakfast())
        XCTAssertEqual(scheduler.scheduledCount, 0)
    }
}
