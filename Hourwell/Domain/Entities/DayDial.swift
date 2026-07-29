import Foundation

/// One day's worth of intakes, signals and computed links on the radial dial.
public struct DayDial: Hashable, Codable, Sendable {
    public let day: Date
    public var intakes: [Intake]
    public var signals: [Signal]
    public var links: [ArcLink]

    public init(
        day: Date,
        intakes: [Intake] = [],
        signals: [Signal] = [],
        links: [ArcLink] = []
    ) {
        self.day = day
        self.intakes = intakes
        self.signals = signals
        self.links = links
    }

    /// True when there is nothing to draw on the dial.
    public var isEmpty: Bool { intakes.isEmpty && signals.isEmpty }
}
