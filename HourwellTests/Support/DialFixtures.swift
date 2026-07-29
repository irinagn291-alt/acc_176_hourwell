import Foundation
@testable import Hourwell

enum DialFixtures {
    static let breakfastTime = Date(timeIntervalSince1970: 30_000)
    static let lunchTime = Date(timeIntervalSince1970: 45_000)
    static let symptomTime = Date(timeIntervalSince1970: 50_000)

    static func breakfast() -> Intake {
        Intake(kind: .breakfast, note: "Oats", recordedAt: breakfastTime)
    }

    static func lunch() -> Intake {
        Intake(kind: .lunch, note: "Soup", recordedAt: lunchTime)
    }

    static func bloating() -> Signal {
        Signal(kind: .bloating, severity: 4, recordedAt: symptomTime)
    }
}
