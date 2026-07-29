import Foundation

/// Builds trend data across a date range for charts.
public struct BuildTrendSnapshotUseCase: Sendable {
    private let intakeRepository: IntakeRepository
    private let signalRepository: SignalRepository
    private let computeLinks: ComputeArcLinksUseCase
    private let findTriggers: FindLikelyTriggersUseCase

    public init(
        intakeRepository: IntakeRepository,
        signalRepository: SignalRepository,
        computeLinks: ComputeArcLinksUseCase = ComputeArcLinksUseCase(),
        findTriggers: FindLikelyTriggersUseCase = FindLikelyTriggersUseCase()
    ) {
        self.intakeRepository = intakeRepository
        self.signalRepository = signalRepository
        self.computeLinks = computeLinks
        self.findTriggers = findTriggers
    }

    /// Aggregates trends from `start` through `end` inclusive.
    public func callAsFunction(
        from start: Date,
        to end: Date,
        calendar: Calendar = .current
    ) async throws -> TrendSnapshot {
        let intakes = try await intakeRepository.fetch(from: start, to: end)
        let signals = try await signalRepository.fetch(from: start, to: end)
        let links = computeLinks(intakes: intakes, signals: signals)

        let averageDelay: Double
        if links.isEmpty {
            averageDelay = 0
        } else {
            averageDelay = Double(links.map(\.delayMinutes).reduce(0, +)) / Double(links.count)
        }

        var daily: [TrendSnapshot.DailyCount] = []
        var cursor = calendar.startOfDay(for: start)
        let endDay = calendar.startOfDay(for: end)
        while cursor <= endDay {
            let next = calendar.date(byAdding: .day, value: 1, to: cursor) ?? cursor.addingTimeInterval(86_400)
            let dayIntakes = intakes.filter { $0.recordedAt >= cursor && $0.recordedAt < next }
            let daySignals = signals.filter { $0.recordedAt >= cursor && $0.recordedAt < next }
            let dayLinks = computeLinks(intakes: dayIntakes, signals: daySignals)
            daily.append(
                TrendSnapshot.DailyCount(
                    day: cursor,
                    intakeCount: dayIntakes.count,
                    signalCount: daySignals.count,
                    linkCount: dayLinks.count
                )
            )
            cursor = next
        }

        return TrendSnapshot(
            dailyCounts: daily,
            averageDelayMinutes: averageDelay,
            likelyTriggers: findTriggers(intakes: intakes, signals: signals)
        )
    }
}
