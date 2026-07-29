import Foundation

/// Filter scope for the journal ledger.
public enum JournalFilterScope: String, CaseIterable, Sendable, Hashable {
    case all
    case intakes
    case signals

    public var label: String {
        switch self {
        case .all: return "All"
        case .intakes: return "Intakes"
        case .signals: return "Signals"
        }
    }
}

/// Pure search/filter helpers for journal entries.
public enum JournalFilterLogic {
    /// Returns intakes whose kind label or note contains the query (case-insensitive).
    public static func filterIntakes(_ intakes: [Intake], query: String) -> [Intake] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return intakes }
        return intakes.filter { intake in
            intake.kind.label.localizedCaseInsensitiveContains(trimmed)
                || intake.note.localizedCaseInsensitiveContains(trimmed)
                || intake.portion.label.localizedCaseInsensitiveContains(trimmed)
        }
    }

    /// Returns signals whose kind label or note contains the query (case-insensitive).
    public static func filterSignals(_ signals: [Signal], query: String) -> [Signal] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return signals }
        return signals.filter { signal in
            signal.kind.label.localizedCaseInsensitiveContains(trimmed)
                || signal.note.localizedCaseInsensitiveContains(trimmed)
                || "severity \(signal.severity)".localizedCaseInsensitiveContains(trimmed)
        }
    }

    /// Whether a section should appear for the given scope.
    public static func showsIntakes(_ scope: JournalFilterScope) -> Bool {
        scope != .signals
    }

    /// Whether a section should appear for the given scope.
    public static func showsSignals(_ scope: JournalFilterScope) -> Bool {
        scope != .intakes
    }
}
