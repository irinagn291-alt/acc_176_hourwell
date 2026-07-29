import Foundation
import Observation

@Observable
@MainActor
final class JournalViewModel {
    private(set) var intakes: [Intake] = []
    private(set) var signals: [Signal] = []
    private(set) var isLoading = false
    var searchQuery: String = ""
    var scope: JournalFilterScope = .all

    private let loadIntakes: LoadIntakesUseCase
    private let loadSignals: LoadSignalsUseCase
    private let deleteIntake: DeleteIntakeUseCase
    private let deleteSignal: DeleteSignalUseCase

    init(
        loadIntakes: LoadIntakesUseCase,
        loadSignals: LoadSignalsUseCase,
        deleteIntake: DeleteIntakeUseCase,
        deleteSignal: DeleteSignalUseCase
    ) {
        self.loadIntakes = loadIntakes
        self.loadSignals = loadSignals
        self.deleteIntake = deleteIntake
        self.deleteSignal = deleteSignal
    }

    var filteredIntakes: [Intake] {
        guard JournalFilterLogic.showsIntakes(scope) else { return [] }
        return JournalFilterLogic.filterIntakes(intakes, query: searchQuery)
    }

    var filteredSignals: [Signal] {
        guard JournalFilterLogic.showsSignals(scope) else { return [] }
        return JournalFilterLogic.filterSignals(signals, query: searchQuery)
    }

    var isEmpty: Bool {
        intakes.isEmpty && signals.isEmpty
    }

    var filteredIsEmpty: Bool {
        filteredIntakes.isEmpty && filteredSignals.isEmpty
    }

    func load() async {
        isLoading = true
        do {
            intakes = try await loadIntakes()
            signals = try await loadSignals()
        } catch {}
        isLoading = false
    }

    func removeIntake(_ intake: Intake) async {
        try? await deleteIntake(id: intake.id)
        await load()
    }

    func removeSignal(_ signal: Signal) async {
        try? await deleteSignal(id: signal.id)
        await load()
    }
}
