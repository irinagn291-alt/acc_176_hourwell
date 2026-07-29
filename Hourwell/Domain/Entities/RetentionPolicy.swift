import Foundation

/// How long diary entries are kept before automatic pruning.
public struct RetentionPolicy: Hashable, Codable, Sendable {
    public var keepDays: Int

    public init(keepDays: Int = 365) {
        self.keepDays = keepDays
    }

    public static let `default` = RetentionPolicy()

    /// Preset options offered in settings.
    public static let presets: [Int] = [30, 90, 180, 365, 730]
}
