import Foundation

/// Relative portion size logged with an intake.
public enum IntakePortion: Int, CaseIterable, Codable, Sendable, Hashable, Identifiable {
    case small = 1
    case medium = 2
    case large = 3

    public var id: Int { rawValue }

    public var label: String {
        switch self {
        case .small: return "Small"
        case .medium: return "Medium"
        case .large: return "Large"
        }
    }
}
