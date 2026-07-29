import SwiftUI

/// Typography tokens for the railway clock aesthetic.
public enum DialType {
    public static func label(_ size: CGFloat = 15, weight: Font.Weight = .regular) -> Font {
        .custom("Helvetica Neue", size: size).weight(weight)
    }

    public static func time(_ size: CGFloat = 13) -> Font {
        .system(size: size, design: .monospaced)
    }

    public static func title(_ size: CGFloat = 20) -> Font {
        label(size, weight: .medium)
    }

    public static func caption(_ size: CGFloat = 11) -> Font {
        label(size)
    }
}
