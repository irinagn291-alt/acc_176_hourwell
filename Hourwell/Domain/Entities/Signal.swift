import Foundation

/// A logged bodily signal at a specific time.
public struct Signal: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public var kind: SignalKind
    public var severity: Int
    public var note: String
    public var recordedAt: Date

    public init(
        id: UUID = UUID(),
        kind: SignalKind,
        severity: Int = 3,
        note: String = "",
        recordedAt: Date = Date()
    ) {
        self.id = id
        self.kind = kind
        self.severity = severity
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
