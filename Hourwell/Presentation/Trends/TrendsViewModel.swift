import Foundation
import Observation

@Observable
@MainActor
final class TrendsViewModel {
    private(set) var snapshot: TrendSnapshot?
    private(set) var isLoading = false

    private let buildTrends: BuildTrendSnapshotUseCase
    private let findTriggers: FindLikelyTriggersUseCase

    init(buildTrends: BuildTrendSnapshotUseCase, findTriggers: FindLikelyTriggersUseCase) {
        self.buildTrends = buildTrends
        self.findTriggers = findTriggers
    }

    func load(calendar: Calendar = .current) async {
        isLoading = true
        let end = calendar.startOfDay(for: Date())
        let start = calendar.date(byAdding: .day, value: -6, to: end) ?? end
        do {
            snapshot = try await buildTrends(from: start, to: end, calendar: calendar)
        } catch {
            snapshot = nil
        }
        isLoading = false
    }
}
