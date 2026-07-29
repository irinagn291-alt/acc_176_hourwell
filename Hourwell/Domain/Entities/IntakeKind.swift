import Foundation

/// Categories of food intake, each with a distinct Isotype pictogram.
public enum IntakeKind: String, CaseIterable, Codable, Sendable, Hashable, Identifiable {
    case breakfast
    case lunch
    case dinner
    case snack
    case drink

    public var id: String { rawValue }

    /// Short label for the ledger and dial.
    public var label: String {
        switch self {
        case .breakfast: return "Breakfast"
        case .lunch: return "Lunch"
        case .dinner: return "Dinner"
        case .snack: return "Snack"
        case .drink: return "Drink"
        }
    }
}
