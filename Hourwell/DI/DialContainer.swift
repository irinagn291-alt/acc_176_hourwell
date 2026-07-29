import Foundation

/// Dependency container with singleton repos and per-request view models.
@MainActor
final class DialContainer {
    let store: HourwellDataStore
    let intakeRepository: IntakeRepository
    let signalRepository: SignalRepository
    let settings: SettingsStore
    let reportRenderer: DiaryReportRendering
    let notificationScheduler: NotificationScheduling

    init(
        store: HourwellDataStore,
        settings: SettingsStore = UserDefaultsSettingsStore(),
        reportRenderer: DiaryReportRendering = HourwellPDFRenderer(),
        notificationScheduler: NotificationScheduling = HourwellNotificationScheduler()
    ) {
        self.store = store
        self.intakeRepository = CoreDataIntakeRepository(store: store)
        self.signalRepository = CoreDataSignalRepository(store: store)
        self.settings = settings
        self.reportRenderer = reportRenderer
        self.notificationScheduler = notificationScheduler
    }

    static func preview() -> DialContainer {
        let store = try! HourwellDataStore(location: .inMemory)
        return DialContainer(
            store: store,
            settings: UserDefaultsSettingsStore(
                defaults: UserDefaults(suiteName: "com.hourwell.diary.preview") ?? .standard
            )
        )
    }

    // MARK: Use cases

    let computeLinks = ComputeArcLinksUseCase()
    let compareDials = CompareDayDialsUseCase()

    var buildDial: BuildDayDialUseCase {
        BuildDayDialUseCase(
            intakeRepository: intakeRepository,
            signalRepository: signalRepository,
            computeLinks: computeLinks
        )
    }

    var buildTrends: BuildTrendSnapshotUseCase {
        BuildTrendSnapshotUseCase(
            intakeRepository: intakeRepository,
            signalRepository: signalRepository,
            computeLinks: computeLinks
        )
    }

    let findTriggers = FindLikelyTriggersUseCase()

    var loadIntakes: LoadIntakesUseCase { LoadIntakesUseCase(repository: intakeRepository) }
    var loadIntake: LoadIntakeUseCase { LoadIntakeUseCase(repository: intakeRepository) }
    var createIntake: CreateIntakeUseCase { CreateIntakeUseCase(repository: intakeRepository) }
    var updateIntake: UpdateIntakeUseCase { UpdateIntakeUseCase(repository: intakeRepository) }
    var deleteIntake: DeleteIntakeUseCase { DeleteIntakeUseCase(repository: intakeRepository) }

    var loadSignals: LoadSignalsUseCase { LoadSignalsUseCase(repository: signalRepository) }
    var loadSignal: LoadSignalUseCase { LoadSignalUseCase(repository: signalRepository) }
    var createSignal: CreateSignalUseCase { CreateSignalUseCase(repository: signalRepository) }
    var updateSignal: UpdateSignalUseCase { UpdateSignalUseCase(repository: signalRepository) }
    var deleteSignal: DeleteSignalUseCase { DeleteSignalUseCase(repository: signalRepository) }

    var loadPreferences: LoadPreferencesUseCase { LoadPreferencesUseCase(settings: settings) }
    var savePreferences: SavePreferencesUseCase { SavePreferencesUseCase(settings: settings) }
    var hasCompletedOnboarding: HasCompletedOnboardingUseCase {
        HasCompletedOnboardingUseCase(settings: settings)
    }

    var scheduleFollowUp: ScheduleFollowUpReminderUseCase {
        ScheduleFollowUpReminderUseCase(settings: settings, scheduler: notificationScheduler)
    }

    var exportPDF: ExportPDFReportUseCase {
        ExportPDFReportUseCase(buildDial: buildDial, buildTrends: buildTrends, renderer: reportRenderer)
    }

    var applyRetention: ApplyRetentionPolicyUseCase {
        ApplyRetentionPolicyUseCase(
            intakeRepository: intakeRepository,
            signalRepository: signalRepository,
            settings: settings
        )
    }

    var resetData: ResetDataUseCase {
        ResetDataUseCase(
            intakeRepository: intakeRepository,
            signalRepository: signalRepository,
            settings: settings,
            scheduler: notificationScheduler
        )
    }

    // MARK: View models

    func makeTodayViewModel() -> TodayViewModel {
        TodayViewModel(
            buildDial: buildDial,
            createIntake: createIntake,
            createSignal: createSignal,
            scheduleFollowUp: scheduleFollowUp,
            loadPreferences: loadPreferences
        )
    }

    func makeJournalViewModel() -> JournalViewModel {
        JournalViewModel(
            loadIntakes: loadIntakes,
            loadSignals: loadSignals,
            deleteIntake: deleteIntake,
            deleteSignal: deleteSignal
        )
    }

    func makeTrendsViewModel() -> TrendsViewModel {
        TrendsViewModel(buildTrends: buildTrends, findTriggers: findTriggers)
    }

    func makeSettingsViewModel() -> SettingsViewModel {
        SettingsViewModel(
            loadPreferences: loadPreferences,
            savePreferences: savePreferences,
            exportPDF: exportPDF,
            applyRetention: applyRetention,
            resetData: resetData,
            notificationScheduler: notificationScheduler
        )
    }

    func makeOnboardingViewModel() -> OnboardingViewModel {
        OnboardingViewModel(savePreferences: savePreferences, notificationScheduler: notificationScheduler)
    }

    func makeQuickLogMealViewModel(day: Date = Date()) -> QuickLogMealViewModel {
        QuickLogMealViewModel(
            createIntake: createIntake,
            scheduleFollowUp: scheduleFollowUp,
            loadPreferences: loadPreferences,
            day: day
        )
    }

    func makeQuickLogSignalViewModel(day: Date = Date()) -> QuickLogSignalViewModel {
        QuickLogSignalViewModel(
            createSignal: createSignal,
            loadPreferences: loadPreferences,
            day: day
        )
    }

    func makeDayCompareViewModel() -> DayCompareViewModel {
        DayCompareViewModel(buildDial: buildDial)
    }

    func makeTriggerLibraryViewModel() -> TriggerLibraryViewModel {
        TriggerLibraryViewModel(
            loadIntakes: loadIntakes,
            loadSignals: loadSignals,
            findTriggers: findTriggers
        )
    }

    func makeMarkDetailViewModel(mode: MarkDetailViewModel.Mode) -> MarkDetailViewModel {
        MarkDetailViewModel(
            mode: mode,
            loadIntake: loadIntake,
            loadSignal: loadSignal,
            updateIntake: updateIntake,
            updateSignal: updateSignal,
            deleteIntake: deleteIntake,
            deleteSignal: deleteSignal,
            loadIntakes: loadIntakes,
            loadSignals: loadSignals,
            computeLinks: computeLinks
        )
    }

    func makeReportPreviewViewModel() -> ReportPreviewViewModel {
        ReportPreviewViewModel(exportPDF: exportPDF)
    }

    func makeFollowUpReminderViewModel() -> FollowUpReminderViewModel {
        FollowUpReminderViewModel(
            loadPreferences: loadPreferences,
            savePreferences: savePreferences,
            notificationScheduler: notificationScheduler
        )
    }

    func makeRetentionPolicyViewModel() -> RetentionPolicyViewModel {
        RetentionPolicyViewModel(
            loadPreferences: loadPreferences,
            savePreferences: savePreferences,
            applyRetention: applyRetention
        )
    }
}
