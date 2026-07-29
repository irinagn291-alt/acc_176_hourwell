import Foundation
import Observation

@Observable
@MainActor
final class TodayViewModel {
    private(set) var dial: DayDial?
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    var selectedDay = Date()
    var selection: DialMarkSelection?

    private let buildDial: BuildDayDialUseCase
    private let createIntake: CreateIntakeUseCase
    private let createSignal: CreateSignalUseCase
    private let scheduleFollowUp: ScheduleFollowUpReminderUseCase
    private let loadPreferences: LoadPreferencesUseCase

    init(
        buildDial: BuildDayDialUseCase,
        createIntake: CreateIntakeUseCase,
        createSignal: CreateSignalUseCase,
        scheduleFollowUp: ScheduleFollowUpReminderUseCase,
        loadPreferences: LoadPreferencesUseCase
    ) {
        self.buildDial = buildDial
        self.createIntake = createIntake
        self.createSignal = createSignal
        self.scheduleFollowUp = scheduleFollowUp
        self.loadPreferences = loadPreferences
    }

    func load() async {
        isLoading = true
        errorMessage = nil
        do {
            dial = try await buildDial(day: selectedDay)
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func logIntake(kind: IntakeKind, note: String = "") async {
        let intake = Intake(kind: kind, note: note, recordedAt: selectedDay)
        do {
            _ = try await createIntake(intake)
            await scheduleFollowUp(after: intake)
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func logSignal(kind: SignalKind, severity: Int, note: String = "") async {
        let signal = Signal(kind: kind, severity: severity, note: note, recordedAt: selectedDay)
        do {
            _ = try await createSignal(signal)
            await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func trackedIntakeKinds() async -> Set<IntakeKind> {
        await loadPreferences().trackedIntakeKinds
    }

    func trackedSignalKinds() async -> Set<SignalKind> {
        await loadPreferences().trackedSignalKinds
    }
}
