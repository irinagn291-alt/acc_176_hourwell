import XCTest
@testable import Hourwell

final class JournalFilterLogicTests: XCTestCase {
    func test_givenQueryMatchingKind_whenFilteringIntakes_thenKeepsMatch() {
        let intakes = [
            Intake(kind: .breakfast, note: "toast"),
            Intake(kind: .dinner, note: "soup")
        ]
        let filtered = JournalFilterLogic.filterIntakes(intakes, query: "break")
        XCTAssertEqual(filtered.map(\.kind), [.breakfast])
    }

    func test_givenQueryMatchingNote_whenFilteringSignals_thenKeepsMatch() {
        let signals = [
            Signal(kind: .pain, severity: 2, note: "after coffee"),
            Signal(kind: .nausea, severity: 4, note: "mild")
        ]
        let filtered = JournalFilterLogic.filterSignals(signals, query: "coffee")
        XCTAssertEqual(filtered.map(\.kind), [.pain])
    }

    func test_givenEmptyQuery_whenFiltering_thenReturnsAll() {
        let intakes = [Intake(kind: .drink)]
        XCTAssertEqual(JournalFilterLogic.filterIntakes(intakes, query: "  ").count, 1)
    }

    func test_givenScopeSignals_whenCheckingShows_thenHidesIntakes() {
        XCTAssertFalse(JournalFilterLogic.showsIntakes(.signals))
        XCTAssertTrue(JournalFilterLogic.showsSignals(.signals))
        XCTAssertTrue(JournalFilterLogic.showsIntakes(.all))
    }

    func test_givenPortionQuery_whenFilteringIntakes_thenMatchesPortionLabel() {
        let intakes = [
            Intake(kind: .lunch, portion: .large, note: ""),
            Intake(kind: .lunch, portion: .small, note: "")
        ]
        let filtered = JournalFilterLogic.filterIntakes(intakes, query: "large")
        XCTAssertEqual(filtered.count, 1)
        XCTAssertEqual(filtered.first?.portion, .large)
    }
}
