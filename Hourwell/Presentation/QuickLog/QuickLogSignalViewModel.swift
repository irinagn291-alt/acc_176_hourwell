import Foundation
import Observation

@Observable
@MainActor
final class QuickLogSignalViewModel {
    var kind: SignalKind = .pain
    var severity: Int = 3
    var note: String = ""
    var recordedAt: Date = Date()
    private(set) var isSaving = false
    private(set) var errorMessage: String?

    private let createSignal: CreateSignalUseCase
    private let loadPreferences: LoadPreferencesUseCase
    private(set) var trackedKinds: [SignalKind] = SignalKind.allCases

    init(
        createSignal: CreateSignalUseCase,
        loadPreferences: LoadPreferencesUseCase,
        day: Date = Date()
    ) {
        self.createSignal = createSignal
        self.loadPreferences = loadPreferences
        self.recordedAt = day
    }

    func prepare() async {
        let prefs = await loadPreferences()
        trackedKinds = SignalKind.allCases.filter { prefs.trackedSignalKinds.contains($0) }
        if let first = trackedKinds.first, !trackedKinds.contains(kind) {
            kind = first
        }
    }

    func save() async -> Bool {
        isSaving = true
        errorMessage = nil
        let signal = Signal(kind: kind, severity: severity, note: note, recordedAt: recordedAt)
        do {
            _ = try await createSignal(signal)
            isSaving = false
            return true
        } catch {
            errorMessage = error.localizedDescription
            isSaving = false
            return false
        }
    }
}
