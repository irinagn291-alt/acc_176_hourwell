import Foundation
import Observation

@Observable
@MainActor
final class OnboardingViewModel {
    var step: Int = 0
    var trackedIntakes: Set<IntakeKind> = []
    var trackedSignals: Set<SignalKind> = []
    var followUpEnabled = false

    private let savePreferences: SavePreferencesUseCase
    private let notificationScheduler: NotificationScheduling

    init(savePreferences: SavePreferencesUseCase, notificationScheduler: NotificationScheduling) {
        self.savePreferences = savePreferences
        self.notificationScheduler = notificationScheduler
    }

    /// LIVE dial that fills as goals are chosen across the five steps.
    var previewDial: DayDial {
        var intakes: [Intake] = []
        var signals: [Signal] = []
        let base = Calendar.current.startOfDay(for: Date())

        let intakeSlots: [(IntakeKind, TimeInterval)] = [
            (.breakfast, 8 * 3600),
            (.lunch, 13 * 3600),
            (.dinner, 19 * 3600),
            (.snack, 16 * 3600),
            (.drink, 10 * 3600 + 1800)
        ]
        for (kind, offset) in intakeSlots where trackedIntakes.contains(kind) {
            intakes.append(Intake(kind: kind, recordedAt: base.addingTimeInterval(offset)))
        }

        let signalSlots: [(SignalKind, TimeInterval, Int)] = [
            (.bloating, 15 * 3600, 3),
            (.fatigue, 17 * 3600, 2),
            (.pain, 20 * 3600 + 900, 4),
            (.nausea, 14 * 3600, 2),
            (.headache, 11 * 3600, 3),
            (.other, 21 * 3600, 1)
        ]
        for (kind, offset, severity) in signalSlots where trackedSignals.contains(kind) {
            signals.append(
                Signal(kind: kind, severity: severity, recordedAt: base.addingTimeInterval(offset))
            )
        }

        // Steps 0 and 4 still show a faint sample when nothing is chosen yet.
        if step == 0 && intakes.isEmpty && signals.isEmpty {
            intakes = [
                Intake(kind: .breakfast, recordedAt: base.addingTimeInterval(8 * 3600)),
                Intake(kind: .lunch, recordedAt: base.addingTimeInterval(13 * 3600))
            ]
            signals = [
                Signal(kind: .bloating, severity: 3, recordedAt: base.addingTimeInterval(15 * 3600))
            ]
        }

        let links = ComputeArcLinksUseCase()(intakes: intakes, signals: signals)
        return DayDial(day: base, intakes: intakes, signals: signals, links: links)
    }

    func toggleIntake(_ kind: IntakeKind) {
        if trackedIntakes.contains(kind) {
            trackedIntakes.remove(kind)
        } else {
            trackedIntakes.insert(kind)
        }
    }

    func toggleSignal(_ kind: SignalKind) {
        if trackedSignals.contains(kind) {
            trackedSignals.remove(kind)
        } else {
            trackedSignals.insert(kind)
        }
    }

    func advance() {
        step = min(step + 1, 4)
        if step == 1 && trackedIntakes.isEmpty {
            trackedIntakes = [.breakfast, .lunch, .dinner]
        }
        if step == 2 && trackedSignals.isEmpty {
            trackedSignals = [.bloating, .fatigue]
        }
    }

    func complete() async {
        if followUpEnabled {
            _ = await notificationScheduler.requestAuthorization()
        }
        if trackedIntakes.isEmpty {
            trackedIntakes = Set(IntakeKind.allCases)
        }
        if trackedSignals.isEmpty {
            trackedSignals = Set(SignalKind.allCases)
        }
        var prefs = DialPreferences.fresh
        prefs.hasCompletedOnboarding = true
        prefs.trackedIntakeKinds = trackedIntakes
        prefs.trackedSignalKinds = trackedSignals
        prefs.followUpReminderEnabled = followUpEnabled
        await savePreferences(prefs)
    }
}
