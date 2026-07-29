import Foundation
import Observation

@Observable
@MainActor
final class DayCompareViewModel {
    var leftDay: Date
    var rightDay: Date
    private(set) var comparison: DayDialComparison?
    private(set) var isLoading = false
    private(set) var errorMessage: String?

    private let buildDial: BuildDayDialUseCase
    private let compare = CompareDayDialsUseCase()

    init(buildDial: BuildDayDialUseCase, calendar: Calendar = .current) {
        self.buildDial = buildDial
        let today = calendar.startOfDay(for: Date())
        self.leftDay = calendar.date(byAdding: .day, value: -1, to: today) ?? today
        self.rightDay = today
    }

    func load() async {
        isLoading = true
        errorMessage = nil
        do {
            let left = try await buildDial(day: leftDay)
            let right = try await buildDial(day: rightDay)
            comparison = compare(left: left, right: right)
        } catch {
            errorMessage = error.localizedDescription
            comparison = nil
        }
        isLoading = false
    }
}
