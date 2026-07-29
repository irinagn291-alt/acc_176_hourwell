import XCTest
@testable import Hourwell

final class FindLikelyTriggersUseCaseTests: XCTestCase {
    func test_givenRepeatedPattern_whenFindingTriggers_thenCandidateIsReturned() {
        let base = Date(timeIntervalSince1970: 0)
        let intakes = (0..<3).map { i in
            Intake(kind: .dairyEquivalent, recordedAt: base.addingTimeInterval(Double(i * 86_400)))
        }
        let signals = (0..<3).map { i in
            Signal(kind: .bloating, severity: 3, recordedAt: base.addingTimeInterval(Double(i * 86_400 + 3600)))
        }
        let subject = FindLikelyTriggersUseCase()
        let triggers = subject(intakes: intakes, signals: signals)
        XCTAssertFalse(triggers.isEmpty)
    }
}

private extension IntakeKind {
    static var dairyEquivalent: IntakeKind { .lunch }
}
