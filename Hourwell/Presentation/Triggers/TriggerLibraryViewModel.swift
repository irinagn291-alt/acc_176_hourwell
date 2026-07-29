import Foundation
import Observation

@Observable
@MainActor
final class TriggerLibraryViewModel {
    private(set) var triggers: [TrendSnapshot.TriggerCandidate] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?

    private let loadIntakes: LoadIntakesUseCase
    private let loadSignals: LoadSignalsUseCase
    private let findTriggers: FindLikelyTriggersUseCase

    init(
        loadIntakes: LoadIntakesUseCase,
        loadSignals: LoadSignalsUseCase,
        findTriggers: FindLikelyTriggersUseCase
    ) {
        self.loadIntakes = loadIntakes
        self.loadSignals = loadSignals
        self.findTriggers = findTriggers
    }

    func load() async {
        isLoading = true
        errorMessage = nil
        do {
            let intakes = try await loadIntakes()
            let signals = try await loadSignals()
            triggers = findTriggers(intakes: intakes, signals: signals)
        } catch {
            errorMessage = error.localizedDescription
            triggers = []
        }
        isLoading = false
    }
}
