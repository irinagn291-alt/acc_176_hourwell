import XCTest
@testable import Hourwell

final class ResetDataUseCaseTests: XCTestCase {
    func test_givenPopulatedStore_whenResetting_thenEverythingIsCleared() async throws {
        let intakeRepo = RecordingIntakeRepository([DialFixtures.breakfast()])
        let signalRepo = RecordingSignalRepository([DialFixtures.bloating()])
        let store = MemorySettingsStore()
        let scheduler = SpyNotificationScheduler()
        let subject = ResetDataUseCase(
            intakeRepository: intakeRepo,
            signalRepository: signalRepo,
            settings: store,
            scheduler: scheduler
        )
        try await subject()
        XCTAssertTrue(intakeRepo.stored.isEmpty)
        XCTAssertTrue(signalRepo.stored.isEmpty)
        let prefs = await store.load()
        XCTAssertFalse(prefs.hasCompletedOnboarding)
        XCTAssertTrue(scheduler.cancelled)
    }
}
