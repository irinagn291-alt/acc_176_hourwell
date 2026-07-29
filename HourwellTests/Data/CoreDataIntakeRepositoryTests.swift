import XCTest
@testable import Hourwell

final class CoreDataIntakeRepositoryTests: XCTestCase {
    private var store: HourwellDataStore!

    override func setUp() async throws {
        store = try HourwellDataStore(location: .inMemory)
    }

    func test_givenSavedIntake_whenFetchingAll_thenItReturns() async throws {
        let repository = CoreDataIntakeRepository(store: store)
        let intake = DialFixtures.breakfast()
        try await repository.save(intake)
        let loaded = try await repository.fetchAll()
        XCTAssertEqual(loaded.count, 1)
        XCTAssertEqual(loaded[0].id, intake.id)
    }

    func test_givenSavedIntake_whenDeleting_thenItIsGone() async throws {
        let repository = CoreDataIntakeRepository(store: store)
        let intake = DialFixtures.breakfast()
        try await repository.save(intake)
        try await repository.delete(id: intake.id)
        let loaded = try await repository.fetch(id: intake.id)
        XCTAssertNil(loaded)
    }
}
