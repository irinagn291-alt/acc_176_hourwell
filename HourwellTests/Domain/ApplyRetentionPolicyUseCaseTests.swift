import XCTest
@testable import Hourwell

final class ApplyRetentionPolicyUseCaseTests: XCTestCase {
    func test_givenOldEntries_whenApplyingRetention_thenTheyAreRemoved() async throws {
        let old = Intake(kind: .snack, recordedAt: Date(timeIntervalSince1970: 0))
        let recent = Intake(kind: .lunch, recordedAt: Date())
        let intakeRepo = RecordingIntakeRepository([old, recent])
        let signalRepo = RecordingSignalRepository()
        var prefs = DialPreferences.fresh
        prefs.retention.keepDays = 30
        let store = MemorySettingsStore(prefs)
        let subject = ApplyRetentionPolicyUseCase(
            intakeRepository: intakeRepo,
            signalRepository: signalRepo,
            settings: store
        )
        let removed = try await subject(now: Date())
        XCTAssertEqual(removed, 1)
        XCTAssertEqual(intakeRepo.stored.count, 1)
    }
}
