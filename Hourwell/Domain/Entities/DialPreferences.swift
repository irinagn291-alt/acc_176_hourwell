import Foundation

/// User preferences stored outside Core Data.
public struct DialPreferences: Hashable, Codable, Sendable {
    public var hasCompletedOnboarding: Bool
    public var trackedIntakeKinds: Set<IntakeKind>
    public var trackedSignalKinds: Set<SignalKind>
    public var followUpReminderEnabled: Bool
    public var followUpDelayHours: Int
    public var retention: RetentionPolicy

    public init(
        hasCompletedOnboarding: Bool = false,
        trackedIntakeKinds: Set<IntakeKind> = Set(IntakeKind.allCases),
        trackedSignalKinds: Set<SignalKind> = Set(SignalKind.allCases),
        followUpReminderEnabled: Bool = false,
        followUpDelayHours: Int = 2,
        retention: RetentionPolicy = .default
    ) {
        self.hasCompletedOnboarding = hasCompletedOnboarding
        self.trackedIntakeKinds = trackedIntakeKinds
        self.trackedSignalKinds = trackedSignalKinds
        self.followUpReminderEnabled = followUpReminderEnabled
        self.followUpDelayHours = followUpDelayHours
        self.retention = retention
    }

    public static let fresh = DialPreferences()
}
