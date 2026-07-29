import Foundation

/// Reads and writes onboarding preferences.
public struct LoadPreferencesUseCase: Sendable {
    private let settings: SettingsStore
    public init(settings: SettingsStore) { self.settings = settings }
    public func callAsFunction() async -> DialPreferences { await settings.load() }
}

public struct SavePreferencesUseCase: Sendable {
    private let settings: SettingsStore
    public init(settings: SettingsStore) { self.settings = settings }
    public func callAsFunction(_ preferences: DialPreferences) async {
        await settings.save(preferences)
    }
}

public struct HasCompletedOnboardingUseCase: Sendable {
    private let settings: SettingsStore
    public init(settings: SettingsStore) { self.settings = settings }
    public func callAsFunction() async -> Bool {
        await settings.load().hasCompletedOnboarding
    }
}
