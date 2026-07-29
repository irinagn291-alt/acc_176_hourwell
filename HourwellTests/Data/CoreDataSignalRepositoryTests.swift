import XCTest
@testable import Hourwell

final class CoreDataSignalRepositoryTests: XCTestCase {
    private var store: HourwellDataStore!

    override func setUp() async throws {
        store = try HourwellDataStore(location: .inMemory)
    }

    func test_givenSavedSignal_whenFetchingAll_thenItReturns() async throws {
        let repository = CoreDataSignalRepository(store: store)
        let signal = DialFixtures.bloating()
        try await repository.save(signal)
        let loaded = try await repository.fetchAll()
        XCTAssertEqual(loaded.count, 1)
        XCTAssertEqual(loaded[0].severity, 4)
    }
}
