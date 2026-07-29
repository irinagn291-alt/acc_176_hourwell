import Foundation
import Observation

@Observable
@MainActor
final class QuickLogMealViewModel {
    var kind: IntakeKind = .lunch
    var portion: IntakePortion = .medium
    var note: String = ""
    var recordedAt: Date = Date()
    private(set) var isSaving = false
    private(set) var errorMessage: String?

    private let createIntake: CreateIntakeUseCase
    private let scheduleFollowUp: ScheduleFollowUpReminderUseCase
    private let loadPreferences: LoadPreferencesUseCase
    private(set) var trackedKinds: [IntakeKind] = IntakeKind.allCases

    init(
        createIntake: CreateIntakeUseCase,
        scheduleFollowUp: ScheduleFollowUpReminderUseCase,
        loadPreferences: LoadPreferencesUseCase,
        day: Date = Date()
    ) {
        self.createIntake = createIntake
        self.scheduleFollowUp = scheduleFollowUp
        self.loadPreferences = loadPreferences
        self.recordedAt = day
    }

    func prepare() async {
        let prefs = await loadPreferences()
        trackedKinds = IntakeKind.allCases.filter { prefs.trackedIntakeKinds.contains($0) }
        if let first = trackedKinds.first, !trackedKinds.contains(kind) {
            kind = first
        }
    }

    func save() async -> Bool {
        isSaving = true
        errorMessage = nil
        let intake = Intake(kind: kind, portion: portion, note: note, recordedAt: recordedAt)
        do {
            _ = try await createIntake(intake)
            await scheduleFollowUp(after: intake)
            isSaving = false
            return true
        } catch {
            errorMessage = error.localizedDescription
            isSaving = false
            return false
        }
    }
}
