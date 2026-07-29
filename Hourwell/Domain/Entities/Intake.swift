import Foundation

/// A logged food intake at a specific time.
public struct Intake: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public var kind: IntakeKind
    public var portion: IntakePortion
    public var note: String
    public var recordedAt: Date

    public init(
        id: UUID = UUID(),
        kind: IntakeKind,
        portion: IntakePortion = .medium,
        note: String = "",
        recordedAt: Date = Date()
    ) {
        self.id = id
        self.kind = kind
        self.portion = portion
        self.note = note
        self.recordedAt = recordedAt
    }

    /// Fraction of the day elapsed at the recorded time, in `0...1`.
    public func dayFraction(calendar: Calendar = .current) -> Double {
        let components = calendar.dateComponents([.hour, .minute, .second], from: recordedAt)
        let totalSeconds = Double((components.hour ?? 0) * 3600 + (components.minute ?? 0) * 60 + (components.second ?? 0))
        return totalSeconds / 86_400
    }
}
