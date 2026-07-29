import Foundation
import Observation

@Observable
@MainActor
final class MarkDetailViewModel {
    enum Mode: Hashable {
        case intake(UUID)
        case signal(UUID)
    }

    let mode: Mode
    private(set) var intake: Intake?
    private(set) var signal: Signal?
    private(set) var linkedArcs: [ArcLink] = []
    private(set) var peerIntakes: [Intake] = []
    private(set) var peerSignals: [Signal] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private(set) var didDelete = false

    var editNote: String = ""
    var editSeverity: Int = 3
    var editPortion: IntakePortion = .medium

    private let loadIntake: LoadIntakeUseCase
    private let loadSignal: LoadSignalUseCase
    private let updateIntake: UpdateIntakeUseCase
    private let updateSignal: UpdateSignalUseCase
    private let deleteIntake: DeleteIntakeUseCase
    private let deleteSignal: DeleteSignalUseCase
    private let loadIntakes: LoadIntakesUseCase
    private let loadSignals: LoadSignalsUseCase
    private let computeLinks: ComputeArcLinksUseCase

    init(
        mode: Mode,
        loadIntake: LoadIntakeUseCase,
        loadSignal: LoadSignalUseCase,
        updateIntake: UpdateIntakeUseCase,
        updateSignal: UpdateSignalUseCase,
        deleteIntake: DeleteIntakeUseCase,
        deleteSignal: DeleteSignalUseCase,
        loadIntakes: LoadIntakesUseCase,
        loadSignals: LoadSignalsUseCase,
        computeLinks: ComputeArcLinksUseCase
    ) {
        self.mode = mode
        self.loadIntake = loadIntake
        self.loadSignal = loadSignal
        self.updateIntake = updateIntake
        self.updateSignal = updateSignal
        self.deleteIntake = deleteIntake
        self.deleteSignal = deleteSignal
        self.loadIntakes = loadIntakes
        self.loadSignals = loadSignals
        self.computeLinks = computeLinks
    }

    func load() async {
        isLoading = true
        errorMessage = nil
        do {
            let intakes = try await loadIntakes()
            let signals = try await loadSignals()
            peerIntakes = intakes
            peerSignals = signals
            let links = computeLinks(intakes: intakes, signals: signals)

            switch mode {
            case .intake(let id):
                let item = try await loadIntake(id: id)
                intake = item
                editNote = item.note
                editPortion = item.portion
                linkedArcs = links.filter { $0.intakeID == id }
            case .signal(let id):
                let item = try await loadSignal(id: id)
                signal = item
                editNote = item.note
                editSeverity = item.severity
                linkedArcs = links.filter { $0.signalID == id }
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func saveEdits() async {
        do {
            switch mode {
            case .intake:
                guard var item = intake else { return }
                item.note = editNote
                item.portion = editPortion
                intake = try await updateIntake(item)
            case .signal:
                guard var item = signal else { return }
                item.note = editNote
                item.severity = editSeverity
                signal = try await updateSignal(item)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func delete() async {
        do {
            switch mode {
            case .intake(let id):
                try await deleteIntake(id: id)
            case .signal(let id):
                try await deleteSignal(id: id)
            }
            didDelete = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func signalLabel(for id: UUID) -> String {
        peerSignals.first { $0.id == id }?.kind.label ?? "Signal"
    }

    func intakeLabel(for id: UUID) -> String {
        peerIntakes.first { $0.id == id }?.kind.label ?? "Intake"
    }
}
