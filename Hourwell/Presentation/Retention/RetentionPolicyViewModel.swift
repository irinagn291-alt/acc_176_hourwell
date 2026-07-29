import Foundation
import Observation

@Observable
@MainActor
final class RetentionPolicyViewModel {
    private(set) var preferences = DialPreferences.fresh
    private(set) var lastPrunedCount: Int?
    private(set) var statusMessage: String?
    private(set) var isApplying = false

    private let loadPreferences: LoadPreferencesUseCase
    private let savePreferences: SavePreferencesUseCase
    private let applyRetention: ApplyRetentionPolicyUseCase

    init(
        loadPreferences: LoadPreferencesUseCase,
        savePreferences: SavePreferencesUseCase,
        applyRetention: ApplyRetentionPolicyUseCase
    ) {
        self.loadPreferences = loadPreferences
        self.savePreferences = savePreferences
        self.applyRetention = applyRetention
    }

    func load() async {
        preferences = await loadPreferences()
    }

    func select(days: Int) async {
        preferences.retention.keepDays = days
        await savePreferences(preferences)
        await apply()
    }

    func apply() async {
        isApplying = true
        do {
            let count = try await applyRetention()
            lastPrunedCount = count
            statusMessage = count == 0
                ? "Retention set to \(preferences.retention.keepDays) days. Nothing pruned."
                : "Removed \(count) old entries."
        } catch {
            statusMessage = error.localizedDescription
        }
        isApplying = false
    }
}
