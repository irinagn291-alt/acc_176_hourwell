import SwiftUI

/// Optional hero art for empty states.
public enum DialEmptyArt: Sendable {
    case none
    case meal
    case signal
    case system(String)
}

/// Empty state for screens with no data.
public struct DialEmptyState: View {
    let title: String
    let detail: String
    var art: DialEmptyArt = .none

    public init(title: String, detail: String, art: DialEmptyArt = .none) {
        self.title = title
        self.detail = detail
        self.art = art
    }

    public var body: some View {
        ContentUnavailableView {
            VStack(spacing: 16) {
                artView
                Text(title)
                    .font(DialType.title())
                    .foregroundStyle(DialPalette.railwayBlack)
            }
        } description: {
            Text(detail)
                .font(DialType.label())
                .foregroundStyle(DialPalette.labelDim)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    @ViewBuilder
    private var artView: some View {
        switch art {
        case .none:
            Image(systemName: "clock")
                .font(.system(size: 36, weight: .light))
                .foregroundStyle(DialPalette.labelDim)
        case .meal:
            Image("DialMealIsotype")
                .resizable()
                .scaledToFit()
                .frame(width: 88, height: 88)
                .accessibilityHidden(true)
        case .signal:
            Image("DialSignalIsotype")
                .resizable()
                .scaledToFit()
                .frame(width: 88, height: 88)
                .accessibilityHidden(true)
        case .system(let name):
            Image(systemName: name)
                .font(.system(size: 36, weight: .light))
                .foregroundStyle(DialPalette.labelDim)
        }
    }
}

/// Full-bleed paper ground using the DialPaper asset.
/// Watermark is heavily scrubbed so body copy stays legible over clock hands.
public struct DialGround<Content: View>: View {
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                DialPaperBackdrop()
            }
    }
}

/// Ground modifier for full-screen backgrounds.
public struct DialGroundModifier: ViewModifier {
    public func body(content: Content) -> some View {
        content.background {
            DialPaperBackdrop()
        }
    }
}

/// Shared paper + scrub. Opacity keeps atmosphere without cutting through text.
private struct DialPaperBackdrop: View {
    var body: some View {
        Image("DialPaper")
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
            .overlay(DialPalette.dial.opacity(0.9))
            .overlay(DialPalette.dialGrey.opacity(0.08))
    }
}

extension View {
    public func dialGround() -> some View {
        modifier(DialGroundModifier())
    }
}
