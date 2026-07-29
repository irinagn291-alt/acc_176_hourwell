import Foundation

/// A mark kind that differs in count between two days.
public struct DifferingMarkSummary: Hashable, Codable, Sendable, Identifiable {
    public enum Category: String, Hashable, Codable, Sendable {
        case intake
        case signal
    }

    public var id: String { "\(category.rawValue)-\(label)" }
    public let category: Category
    public let label: String
    public let leftCount: Int
    public let rightCount: Int

    public init(category: Category, label: String, leftCount: Int, rightCount: Int) {
        self.category = category
        self.label = label
        self.leftCount = leftCount
        self.rightCount = rightCount
    }
}

/// Side-by-side comparison of two day dials.
public struct DayDialComparison: Hashable, Codable, Sendable {
    public let left: DayDial
    public let right: DayDial
    public let differingMarks: [DifferingMarkSummary]

    public init(left: DayDial, right: DayDial, differingMarks: [DifferingMarkSummary]) {
        self.left = left
        self.right = right
        self.differingMarks = differingMarks
    }
}

/// Builds a comparison of two day dials highlighting differing mark counts.
public struct CompareDayDialsUseCase: Sendable {
    public init() {}

    public func callAsFunction(left: DayDial, right: DayDial) -> DayDialComparison {
        var differing: [DifferingMarkSummary] = []

        for kind in IntakeKind.allCases {
            let leftCount = left.intakes.filter { $0.kind == kind }.count
            let rightCount = right.intakes.filter { $0.kind == kind }.count
            if leftCount != rightCount {
                differing.append(
                    DifferingMarkSummary(
                        category: .intake,
                        label: kind.label,
                        leftCount: leftCount,
                        rightCount: rightCount
                    )
                )
            }
        }

        for kind in SignalKind.allCases {
            let leftCount = left.signals.filter { $0.kind == kind }.count
            let rightCount = right.signals.filter { $0.kind == kind }.count
            if leftCount != rightCount {
                differing.append(
                    DifferingMarkSummary(
                        category: .signal,
                        label: kind.label,
                        leftCount: leftCount,
                        rightCount: rightCount
                    )
                )
            }
        }

        return DayDialComparison(left: left, right: right, differingMarks: differing)
    }
}
