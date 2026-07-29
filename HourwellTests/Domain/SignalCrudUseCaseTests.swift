import XCTest
@testable import Hourwell

final class SignalCrudUseCaseTests: XCTestCase {
    func test_givenInvalidSeverity_whenCreating_thenThrows() async {
        let repository = RecordingSignalRepository()
        let signal = Signal(kind: .pain, severity: 9)
        do {
            _ = try await CreateSignalUseCase(repository: repository)(signal)
            XCTFail("Expected invalid severity.")
        } catch let error as HourwellError {
            XCTAssertEqual(error, .invalidSeverity)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func test_givenValidSignal_whenCreating_thenItIsSaved() async throws {
        let repository = RecordingSignalRepository()
        let signal = DialFixtures.bloating()
        let created = try await CreateSignalUseCase(repository: repository)(signal)
        XCTAssertEqual(created.id, signal.id)
    }

    func test_givenMissingSignal_whenDeleting_thenThrows() async {
        let repository = RecordingSignalRepository()
        let missing = UUID()
        do {
            try await DeleteSignalUseCase(repository: repository)(id: missing)
            XCTFail("Expected not found.")
        } catch let error as HourwellError {
            XCTAssertEqual(error, .signalNotFound(missing))
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
}
