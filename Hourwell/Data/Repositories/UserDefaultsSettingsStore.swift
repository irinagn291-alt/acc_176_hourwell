import Foundation

/// UserDefaults backed settings store.
public final class UserDefaultsSettingsStore: SettingsStore, @unchecked Sendable {
    private let defaults: UserDefaults
    private let key = "com.hourwell.diary.preferences"
    private let lock = NSLock()

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    public func load() async -> DialPreferences {
        lock.withLock {
            guard let data = defaults.data(forKey: key),
                  let prefs = try? JSONDecoder().decode(DialPreferences.self, from: data) else {
                return .fresh
            }
            return prefs
        }
    }

    public func save(_ preferences: DialPreferences) async {
        lock.withLock {
            guard let data = try? JSONEncoder().encode(preferences) else { return }
            defaults.set(data, forKey: key)
        }
    }
}
