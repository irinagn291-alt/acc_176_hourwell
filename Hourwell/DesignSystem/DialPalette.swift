import SwiftUI

/// The six colours of the railway clock dial.
public enum DialPalette {
    public static let dial = Color(hex: 0xFCFCFA)
    public static let dialGrey = Color(hex: 0xE4E4E1)
    public static let railwayBlack = Color(hex: 0x1A1A19)
    public static let railwayRed = Color(hex: 0xC6362F)
    public static let mealBlue = Color(hex: 0x41586E)
    public static let symptomBrick = Color(hex: 0x7D4A3E)

    public static let labelDim = railwayBlack.opacity(0.7)
    /// Secondary / disclaimer copy — must stay readable on dialGround.
    public static let labelFaint = railwayBlack.opacity(0.55)

    public static let inventory: [(name: String, color: Color)] = [
        ("dial", dial),
        ("dial grey", dialGrey),
        ("railway black", railwayBlack),
        ("railway red", railwayRed),
        ("meal blue", mealBlue),
        ("symptom brick", symptomBrick)
    ]
}

extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }
}
