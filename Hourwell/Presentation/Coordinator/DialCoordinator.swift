import Observation
import SwiftUI

public enum DialTab: Hashable, Sendable {
    case today
    case journal
    case trends
    case settings
}

public enum DialRoute: Hashable, Sendable {
    case palette
    case dayCompare
    case triggerLibrary
    case triggerDetail(TrendSnapshot.TriggerCandidate)
    case markDetailIntake(UUID)
    case markDetailSignal(UUID)
    case reportPreview
    case followUpReminder
    case retentionPolicy
}

public enum DialSheet: Hashable, Sendable, Identifiable {
    case quickLogMeal
    case quickLogSignal

    public var id: String {
        switch self {
        case .quickLogMeal: return "quickLogMeal"
        case .quickLogSignal: return "quickLogSignal"
        }
    }
}

@Observable
@MainActor
public final class DialCoordinator {
    public var selectedTab: DialTab = .today
    public var path: [DialRoute] = []
    public var sheet: DialSheet?

    public init() {}

    public func openPalette() { path.append(.palette) }
    public func openDayCompare() { path.append(.dayCompare) }
    public func openTriggerLibrary() { path.append(.triggerLibrary) }
    public func openTriggerDetail(_ trigger: TrendSnapshot.TriggerCandidate) {
        path.append(.triggerDetail(trigger))
    }
    public func openMarkDetailIntake(_ id: UUID) { path.append(.markDetailIntake(id)) }
    public func openMarkDetailSignal(_ id: UUID) { path.append(.markDetailSignal(id)) }
    public func openReportPreview() { path.append(.reportPreview) }
    public func openFollowUpReminder() { path.append(.followUpReminder) }
    public func openRetentionPolicy() { path.append(.retentionPolicy) }

    public func presentQuickLogMeal() { sheet = .quickLogMeal }
    public func presentQuickLogSignal() { sheet = .quickLogSignal }
    public func dismissSheet() { sheet = nil }

    public func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }
}
