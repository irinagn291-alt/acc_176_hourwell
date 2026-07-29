import XCTest
@testable import Hourwell

final class CompareDayDialsUseCaseTests: XCTestCase {
    func test_givenDifferentIntakeCounts_whenComparing_thenReportsDifferingMarks() {
        let calendar = Calendar(identifier: .gregorian)
        let leftDay = calendar.date(from: DateComponents(year: 2026, month: 7, day: 1))!
        let rightDay = calendar.date(from: DateComponents(year: 2026, month: 7, day: 2))!

        let left = DayDial(
            day: leftDay,
            intakes: [
                Intake(kind: .breakfast, recordedAt: leftDay.addingTimeInterval(8 * 3600)),
                Intake(kind: .lunch, recordedAt: leftDay.addingTimeInterval(12 * 3600))
            ],
            signals: [
                Signal(kind: .pain, severity: 3, recordedAt: leftDay.addingTimeInterval(10 * 3600))
            ]
        )
        let right = DayDial(
            day: rightDay,
            intakes: [
                Intake(kind: .breakfast, recordedAt: rightDay.addingTimeInterval(8 * 3600))
            ],
            signals: [
                Signal(kind: .pain, severity: 2, recordedAt: rightDay.addingTimeInterval(9 * 3600)),
                Signal(kind: .nausea, severity: 4, recordedAt: rightDay.addingTimeInterval(14 * 3600))
            ]
        )

        let result = CompareDayDialsUseCase()(left: left, right: right)

        XCTAssertEqual(result.left.intakes.count, 2)
        XCTAssertEqual(result.right.intakes.count, 1)
        XCTAssertTrue(result.differingMarks.contains { $0.label == "Lunch" && $0.leftCount == 1 && $0.rightCount == 0 })
        XCTAssertTrue(result.differingMarks.contains { $0.label == "Nausea" && $0.leftCount == 0 && $0.rightCount == 1 })
        XCTAssertFalse(result.differingMarks.contains { $0.label == "Breakfast" })
        XCTAssertFalse(result.differingMarks.contains { $0.label == "Pain" })
    }

    func test_givenIdenticalDays_whenComparing_thenDifferingMarksEmpty() {
        let day = Date(timeIntervalSince1970: 1_700_000_000)
        let dial = DayDial(
            day: day,
            intakes: [Intake(kind: .snack, recordedAt: day)],
            signals: [Signal(kind: .fatigue, severity: 2, recordedAt: day.addingTimeInterval(3600))]
        )
        let result = CompareDayDialsUseCase()(left: dial, right: dial)
        XCTAssertTrue(result.differingMarks.isEmpty)
    }
}
