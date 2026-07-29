import Foundation

/// Identifies intake kinds that frequently precede specific signal kinds.
public struct FindLikelyTriggersUseCase: Sendable {
    private let computeLinks: ComputeArcLinksUseCase

    public init(computeLinks: ComputeArcLinksUseCase = ComputeArcLinksUseCase()) {
        self.computeLinks = computeLinks
    }

    /// Ranks trigger candidates by occurrence count across the given range.
    public func callAsFunction(
        intakes: [Intake],
        signals: [Signal],
        minimumOccurrences: Int = 2
    ) -> [TrendSnapshot.TriggerCandidate] {
        let links = computeLinks(intakes: intakes, signals: signals)
        let intakeByID = Dictionary(uniqueKeysWithValues: intakes.map { ($0.id, $0) })
        let signalByID = Dictionary(uniqueKeysWithValues: signals.map { ($0.id, $0) })

        struct Key: Hashable { let intakeKind: IntakeKind; let signalKind: SignalKind }
        var buckets: [Key: (count: Int, totalDelay: Int)] = [:]

        for link in links {
            guard let intake = intakeByID[link.intakeID],
                  let signal = signalByID[link.signalID] else { continue }
            let key = Key(intakeKind: intake.kind, signalKind: signal.kind)
            var bucket = buckets[key, default: (0, 0)]
            bucket.count += 1
            bucket.totalDelay += link.delayMinutes
            buckets[key] = bucket
        }

        return buckets
            .filter { $0.value.count >= minimumOccurrences }
            .map { key, value in
                TrendSnapshot.TriggerCandidate(
                    intakeKind: key.intakeKind,
                    signalKind: key.signalKind,
                    occurrenceCount: value.count,
                    averageDelayMinutes: Double(value.totalDelay) / Double(value.count)
                )
            }
            .sorted { $0.occurrenceCount > $1.occurrenceCount }
    }
}
