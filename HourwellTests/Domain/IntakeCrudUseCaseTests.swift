import XCTest
@testable import Hourwell

final class IntakeCrudUseCaseTests: XCTestCase {
    func test_givenStoredIntake_whenLoading_thenItReturns() async throws {
        let intake = DialFixtures.breakfast()
        let repository = RecordingIntakeRepository([intake])
        let loaded = try await LoadIntakeUseCase(repository: repository)(id: intake.id)
        XCTAssertEqual(loaded.id, intake.id)
    }

    func test_givenMissingIntake_whenLoading_thenThrows() async {
        let repository = RecordingIntakeRepository()
        let missing = UUID()
        do {
            _ = try await LoadIntakeUseCase(repository: repository)(id: missing)
            XCTFail("Expected not found.")
        } catch let error as HourwellError {
            XCTAssertEqual(error, .intakeNotFound(missing))
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func test_givenNewIntake_whenCreating_thenItIsSaved() async throws {
        let repository = RecordingIntakeRepository()
        let intake = DialFixtures.breakfast()
        let created = try await CreateIntakeUseCase(repository: repository)(intake)
        XCTAssertEqual(created.id, intake.id)
        XCTAssertEqual(repository.calls, [.save(intake.id)])
    }

    func test_givenStoredIntake_whenDeleting_thenItIsRemoved() async throws {
        let intake = DialFixtures.breakfast()
        let repository = RecordingIntakeRepository([intake])
        try await DeleteIntakeUseCase(repository: repository)(id: intake.id)
        XCTAssertTrue(repository.stored.isEmpty)
    }
}
