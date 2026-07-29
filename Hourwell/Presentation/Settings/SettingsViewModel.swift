import Foundation
import Observation

@Observable
@MainActor
final class SettingsViewModel {
    private(set) var preferences = DialPreferences.fresh
    private(set) var exportData: Data?
    private(set) var isExporting = false
    private(set) var statusMessage: String?

    private let loadPreferences: LoadPreferencesUseCase
    private let savePreferences: SavePreferencesUseCase
    private let exportPDF: ExportPDFReportUseCase
    private let applyRetention: ApplyRetentionPolicyUseCase
    private let resetData: ResetDataUseCase
    private let notificationScheduler: NotificationScheduling

    init(
        loadPreferences: LoadPreferencesUseCase,
        savePreferences: SavePreferencesUseCase,
        exportPDF: ExportPDFReportUseCase,
        applyRetention: ApplyRetentionPolicyUseCase,
        resetData: ResetDataUseCase,
        notificationScheduler: NotificationScheduling
    ) {
        self.loadPreferences = loadPreferences
        self.savePreferences = savePreferences
        self.exportPDF = exportPDF
        self.applyRetention = applyRetention
        self.resetData = resetData
        self.notificationScheduler = notificationScheduler
    }

    func load() async {
        preferences = await loadPreferences()
    }

    func toggleFollowUp(_ enabled: Bool) async {
        preferences.followUpReminderEnabled = enabled
        if enabled {
            _ = await notificationScheduler.requestAuthorization()
        }
        await savePreferences(preferences)
    }

    func setRetention(days: Int) async {
        preferences.retention.keepDays = days
        await savePreferences(preferences)
        _ = try? await applyRetention()
    }

    func exportReport() async {
        isExporting = true
        do {
            exportData = try await exportPDF(day: Date())
            statusMessage = "Report ready."
        } catch {
            statusMessage = error.localizedDescription
        }
        isExporting = false
    }

    func resetAll() async {
        do {
            try await resetData()
            preferences = .fresh
            statusMessage = "All data cleared."
        } catch {
            statusMessage = error.localizedDescription
        }
    }
}
