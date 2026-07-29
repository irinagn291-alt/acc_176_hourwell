import Foundation

/// A computed link from an intake to a signal within the correlation window.
public struct ArcLink: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public let intakeID: UUID
    public let signalID: UUID
    /// Minutes from intake to signal.
    public let delayMinutes: Int
    /// Strength in `0...1`, derived from delay and severity.
    public let strength: Double

    public init(
        id: UUID = UUID(),
        intakeID: UUID,
        signalID: UUID,
        delayMinutes: Int,
        strength: Double
    ) {
        self.id = id
        self.intakeID = intakeID
        self.signalID = signalID
        self.delayMinutes = delayMinutes
        self.strength = strength
    }
}
