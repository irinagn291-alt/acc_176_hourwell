import Foundation

/// Categories of bodily signals tracked on the dial.
public enum SignalKind: String, CaseIterable, Codable, Sendable, Hashable, Identifiable {
    case pain
    case nausea
    case fatigue
    case headache
    case bloating
    case other

    public var id: String { rawValue }

    /// Short label for the ledger and dial.
    public var label: String {
        switch self {
        case .pain: return "Pain"
        case .nausea: return "Nausea"
        case .fatigue: return "Fatigue"
        case .headache: return "Headache"
        case .bloating: return "Bloating"
        case .other: return "Other"
        }
    }
}
