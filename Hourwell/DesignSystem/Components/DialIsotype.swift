import SwiftUI

/// Flat Isotype pictograms for intake kinds, drawn — not SF Symbols.
public struct DialIsotype: View {
    let kind: IntakeKind
    var color: Color = DialPalette.mealBlue
    var size: CGFloat = DialMetrics.isotypeSize

    public init(kind: IntakeKind, color: Color = DialPalette.mealBlue, size: CGFloat = DialMetrics.isotypeSize) {
        self.kind = kind
        self.color = color
        self.size = size
    }

    public var body: some View {
        Canvas { context, canvasSize in
            let rect = CGRect(origin: .zero, size: canvasSize)
            let inset = rect.insetBy(dx: size * 0.1, dy: size * 0.1)
            switch kind {
            case .breakfast:
                drawSun(context: &context, in: inset)
            case .lunch:
                drawPlate(context: &context, in: inset)
            case .dinner:
                drawBowl(context: &context, in: inset)
            case .snack:
                drawDot(context: &context, in: inset)
            case .drink:
                drawCup(context: &context, in: inset)
            }
        }
        .frame(width: size, height: size)
        .accessibilityLabel(kind.label)
    }

    private func drawSun(context: inout GraphicsContext, in rect: CGRect) {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let r = rect.width * 0.18
        context.fill(Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)), with: .color(color))
        for i in 0..<8 {
            let angle = Double(i) * .pi / 4
            let inner = CGPoint(x: center.x + cos(angle) * r * 1.4, y: center.y + sin(angle) * r * 1.4)
            let outer = CGPoint(x: center.x + cos(angle) * r * 2.2, y: center.y + sin(angle) * r * 2.2)
            var ray = Path()
            ray.move(to: inner)
            ray.addLine(to: outer)
            context.stroke(ray, with: .color(color), lineWidth: 1.5)
        }
    }

    private func drawPlate(context: inout GraphicsContext, in rect: CGRect) {
        let ellipse = Path(ellipseIn: rect.insetBy(dx: rect.width * 0.08, dy: rect.height * 0.2))
        context.stroke(ellipse, with: .color(color), lineWidth: 1.5)
        let inner = Path(ellipseIn: rect.insetBy(dx: rect.width * 0.22, dy: rect.height * 0.32))
        context.stroke(inner, with: .color(color), lineWidth: 1)
    }

    private func drawBowl(context: inout GraphicsContext, in rect: CGRect) {
        var bowl = Path()
        let left = CGPoint(x: rect.minX + rect.width * 0.1, y: rect.midY)
        let right = CGPoint(x: rect.maxX - rect.width * 0.1, y: rect.midY)
        let bottom = CGPoint(x: rect.midX, y: rect.maxY - rect.height * 0.05)
        bowl.move(to: left)
        bowl.addQuadCurve(to: right, control: bottom)
        context.stroke(bowl, with: .color(color), lineWidth: 1.5)
    }

    private func drawDot(context: inout GraphicsContext, in rect: CGRect) {
        let r = rect.width * 0.22
        let center = CGPoint(x: rect.midX, y: rect.midY)
        context.fill(Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)), with: .color(color))
    }

    private func drawCup(context: inout GraphicsContext, in rect: CGRect) {
        var cup = Path()
        let left = rect.minX + rect.width * 0.2
        let right = rect.maxX - rect.width * 0.35
        let top = rect.minY + rect.height * 0.15
        let bottom = rect.maxY - rect.height * 0.1
        cup.move(to: CGPoint(x: left, y: top))
        cup.addLine(to: CGPoint(x: left + rect.width * 0.05, y: bottom))
        cup.addLine(to: CGPoint(x: right, y: bottom))
        cup.addLine(to: CGPoint(x: right + rect.width * 0.05, y: top))
        cup.closeSubpath()
        context.stroke(cup, with: .color(color), lineWidth: 1.5)
        var handle = Path()
        handle.addArc(
            center: CGPoint(x: right + rect.width * 0.12, y: rect.midY),
            radius: rect.width * 0.12,
            startAngle: .degrees(-60),
            endAngle: .degrees(60),
            clockwise: false
        )
        context.stroke(handle, with: .color(color), lineWidth: 1.5)
    }
}
