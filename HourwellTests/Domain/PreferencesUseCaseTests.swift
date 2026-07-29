import XCTest
@testable import Hourwell

final class PreferencesUseCaseTests: XCTestCase {
    func test_givenFreshStore_whenCheckingOnboarding_thenFalse() async {
        let store = MemorySettingsStore()
        let completed = await HasCompletedOnboardingUseCase(settings: store)()
        XCTAssertFalse(completed)
    }

    func test_givenCompletedPrefs_whenSaving_thenLoadsBack() async {
        let store = MemorySettingsStore()
        var prefs = DialPreferences.fresh
        prefs.hasCompletedOnboarding = true
        await SavePreferencesUseCase(settings: store)(prefs)
        let loaded = await LoadPreferencesUseCase(settings: store)()
        XCTAssertTrue(loaded.hasCompletedOnboarding)
    }
}
