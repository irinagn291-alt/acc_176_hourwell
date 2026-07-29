import Foundation

/// Aggregated trends across a date range for charts.
public struct TrendSnapshot: Hashable, Codable, Sendable {
    public struct DailyCount: Hashable, Codable, Sendable {
        public let day: Date
        public let intakeCount: Int
        public let signalCount: Int
        public let linkCount: Int

        public init(day: Date, intakeCount: Int, signalCount: Int, linkCount: Int) {
            self.day = day
            self.intakeCount = intakeCount
            self.signalCount = signalCount
            self.linkCount = linkCount
        }
    }

    public struct TriggerCandidate: Hashable, Codable, Sendable {
        public let intakeKind: IntakeKind
        public let signalKind: SignalKind
        public let occurrenceCount: Int
        public let averageDelayMinutes: Double

        public init(
            intakeKind: IntakeKind,
            signalKind: SignalKind,
            occurrenceCount: Int,
            averageDelayMinutes: Double
        ) {
            self.intakeKind = intakeKind
            self.signalKind = signalKind
            self.occurrenceCount = occurrenceCount
            self.averageDelayMinutes = averageDelayMinutes
        }
    }

    public let dailyCounts: [DailyCount]
    public let averageDelayMinutes: Double
    public let likelyTriggers: [TriggerCandidate]

    public init(
        dailyCounts: [DailyCount],
        averageDelayMinutes: Double,
        likelyTriggers: [TriggerCandidate]
    ) {
        self.dailyCounts = dailyCounts
        self.averageDelayMinutes = averageDelayMinutes
        self.likelyTriggers = likelyTriggers
    }
}
