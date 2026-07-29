import SwiftUI

/// Selection of a mark on the 24-hour day dial.
public enum DialMarkSelection: Hashable, Sendable {
    case intake(UUID)
    case signal(UUID)
    case link(UUID)
}

/// Hero 24-hour railway dial: circumference marks, Isotype pictograms,
/// correlation arcs inside the disk, and Hilfiker hands.
public struct DialClockView: View {
    let dial: DayDial
    var showHands: Bool = true
    var animateArcs: Bool = true
    var interactive: Bool = false
    @Binding var selection: DialMarkSelection?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var arcProgress: CGFloat = 0

    public init(
        dial: DayDial,
        showHands: Bool = true,
        animateArcs: Bool = true,
        interactive: Bool = false,
        selection: Binding<DialMarkSelection?> = .constant(nil)
    ) {
        self.dial = dial
        self.showHands = showHands
        self.animateArcs = animateArcs
        self.interactive = interactive
        self._selection = selection
    }

    public var body: some View {
        GeometryReader { proxy in
            let size = min(proxy.size.width, proxy.size.height)
            let center = CGPoint(x: proxy.size.width / 2, y: proxy.size.height / 2)
            let radius = size / 2 - DialMetrics.contentPadding

            ZStack {
                dialFace(size: size)

                Canvas { context, canvasSize in
                    let c = CGPoint(x: canvasSize.width / 2, y: canvasSize.height / 2)
                    let r = min(canvasSize.width, canvasSize.height) / 2 - DialMetrics.contentPadding
                    drawOuterRim(context: &context, center: c, radius: r)
                    drawInnerRings(context: &context, center: c, radius: r)
                    drawDayTicks(context: &context, center: c, radius: r)
                    drawHourNumerals(context: &context, center: c, radius: r)
                    drawArcLinks(context: &context, center: c, radius: r, progress: arcProgress)
                    drawSignalMarks(context: &context, center: c, radius: r)
                    drawIntakeMarks(context: &context, center: c, radius: r)
                    drawHub(context: &context, center: c)
                }
                .frame(width: size, height: size)

                if interactive {
                    markHitTargets(size: size, radius: radius)
                }

                if showHands {
                    TimelineView(
                        .animation(minimumInterval: DialMotion.timelineInterval(reduceMotion: reduceMotion))
                    ) { timeline in
                        DialHilfikerHandsView(
                            date: timeline.date,
                            radius: radius,
                            reduceMotion: reduceMotion
                        )
                    }
                }
            }
            .frame(width: size, height: size)
            .position(center)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Day dial")
        .accessibilityValue(accessibilitySummary)
        .onAppear { startArcAnimation() }
        .onChange(of: dial) { _, _ in startArcAnimation() }
    }

    // MARK: - Face chrome

    private func dialFace(size: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(DialPalette.dial)
                .frame(width: size, height: size)
            Circle()
                .stroke(DialPalette.railwayBlack, lineWidth: DialMetrics.hairline)
                .frame(width: size - 2, height: size - 2)
            Circle()
                .stroke(DialPalette.dialGrey, lineWidth: 6)
                .frame(width: size - 14, height: size - 14)
        }
    }

    private func drawOuterRim(context: inout GraphicsContext, center: CGPoint, radius: CGFloat) {
        let rim = Path(ellipseIn: CGRect(
            x: center.x - radius,
            y: center.y - radius,
            width: radius * 2,
            height: radius * 2
        ))
        context.stroke(rim, with: .color(DialPalette.railwayBlack), lineWidth: 1.25)

        let bevel = Path(ellipseIn: CGRect(
            x: center.x - radius + 3,
            y: center.y - radius + 3,
            width: (radius - 3) * 2,
            height: (radius - 3) * 2
        ))
        context.stroke(bevel, with: .color(DialPalette.dialGrey), lineWidth: DialMetrics.hairline)
    }

    private func drawInnerRings(context: inout GraphicsContext, center: CGPoint, radius: CGFloat) {
        for fraction in [0.42, 0.62, 0.82] as [CGFloat] {
            let ringRadius = radius * fraction
            let ring = Path(ellipseIn: CGRect(
                x: center.x - ringRadius,
                y: center.y - ringRadius,
                width: ringRadius * 2,
                height: ringRadius * 2
            ))
            context.stroke(
                ring,
                with: .color(DialPalette.dialGrey.opacity(0.85)),
                lineWidth: DialMetrics.hairline
            )
        }
    }

    /// 24-hour circumference: major ticks each hour, minors each quarter-hour.
    private func drawDayTicks(context: inout GraphicsContext, center: CGPoint, radius: CGFloat) {
        for quarter in 0..<96 {
            let hourIndex = quarter / 4
            let isHour = quarter % 4 == 0
            let isMajor = hourIndex % 6 == 0 && isHour
            let angle = dayAngle(Double(quarter) / 96)
            let length: CGFloat
            let width: CGFloat
            if isMajor {
                length = DialMetrics.tickHour
                width = 1.75
            } else if isHour {
                length = DialMetrics.tickFiveMin
                width = 1.1
            } else {
                length = DialMetrics.tickMinor
                width = 0.55
            }
            let outer = point(on: center, radius: radius - 1, angle: angle)
            let inner = point(on: center, radius: radius - length, angle: angle)
            var tick = Path()
            tick.move(to: inner)
            tick.addLine(to: outer)
            let opacity = isMajor ? 1.0 : (isHour ? 0.72 : 0.4)
            context.stroke(
                tick,
                with: .color(DialPalette.railwayBlack.opacity(opacity)),
                lineWidth: width
            )
        }

        // Traditional 60-tick railway ring inset for the Hilfiker hands.
        let handRing = radius * 0.78
        for minute in 0..<60 {
            let angle = Angle.degrees(Double(minute) / 60 * 360 - 90)
            let isFive = minute % 5 == 0
            let length: CGFloat = isFive ? 6 : 3
            let outer = point(on: center, radius: handRing, angle: angle)
            let inner = point(on: center, radius: handRing - length, angle: angle)
            var tick = Path()
            tick.move(to: inner)
            tick.addLine(to: outer)
            context.stroke(
                tick,
                with: .color(DialPalette.railwayBlack.opacity(isFive ? 0.55 : 0.28)),
                lineWidth: isFive ? 1 : 0.5
            )
        }
    }

    private func drawHourNumerals(context: inout GraphicsContext, center: CGPoint, radius: CGFloat) {
        let labels: [(Int, String)] = [
            (0, "00"), (6, "06"), (12, "12"), (18, "18")
        ]
        for (hour, text) in labels {
            let angle = dayAngle(Double(hour) / 24)
            let pos = point(on: center, radius: radius - DialMetrics.tickHour - 14, angle: angle)
            let resolved = context.resolve(
                Text(text)
                    .font(DialType.label(11, weight: .medium))
                    .foregroundStyle(DialPalette.railwayBlack)
            )
            context.draw(resolved, at: pos, anchor: .center)
        }

        // Secondary hour marks as short bars at 03 / 09 / 15 / 21.
        for hour in [3, 9, 15, 21] {
            let angle = dayAngle(Double(hour) / 24)
            let outer = point(on: center, radius: radius - DialMetrics.tickHour - 4, angle: angle)
            let inner = point(on: center, radius: radius - DialMetrics.tickHour - 10, angle: angle)
            var bar = Path()
            bar.move(to: inner)
            bar.addLine(to: outer)
            context.stroke(bar, with: .color(DialPalette.labelDim), lineWidth: 1.25)
        }
    }

    private func drawHub(context: inout GraphicsContext, center: CGPoint) {
        let hub = Path(ellipseIn: CGRect(x: center.x - 4, y: center.y - 4, width: 8, height: 8))
        context.fill(hub, with: .color(DialPalette.railwayBlack))
        let pin = Path(ellipseIn: CGRect(x: center.x - 1.5, y: center.y - 1.5, width: 3, height: 3))
        context.fill(pin, with: .color(DialPalette.railwayRed))
    }

    // MARK: - Correlation arcs

    private func drawArcLinks(
        context: inout GraphicsContext,
        center: CGPoint,
        radius: CGFloat,
        progress: CGFloat
    ) {
        guard progress > 0 else { return }
        let intakeByID = Dictionary(uniqueKeysWithValues: dial.intakes.map { ($0.id, $0) })
        let signalByID = Dictionary(uniqueKeysWithValues: dial.signals.map { ($0.id, $0) })

        for link in dial.links {
            guard let intake = intakeByID[link.intakeID],
                  let signal = signalByID[link.signalID] else { continue }
            let startAngle = dayAngle(intake.dayFraction())
            let endAngle = dayAngle(signal.dayFraction())
            let arcRadius = radius * (0.48 + link.strength * 0.28)
            let selected = selection == .link(link.id)
            let fullSpan = angularDelta(from: startAngle, to: endAngle)
            let drawnEnd = Angle.degrees(startAngle.degrees + fullSpan * Double(progress))

            var arc = Path()
            arc.addArc(
                center: center,
                radius: arcRadius,
                startAngle: startAngle,
                endAngle: drawnEnd,
                clockwise: false
            )
            context.stroke(
                arc,
                with: .color(
                    DialPalette.railwayBlack.opacity(selected ? 0.85 : 0.22 + link.strength * 0.5)
                ),
                style: StrokeStyle(
                    lineWidth: selected ? DialMetrics.arcStroke + 1 : DialMetrics.arcStroke,
                    lineCap: .round
                )
            )

            // Delay tick near the midpoint of the drawn arc.
            if progress > 0.85 {
                let mid = Angle.degrees(startAngle.degrees + fullSpan * 0.5)
                let tickOuter = point(on: center, radius: arcRadius + 3, angle: mid)
                let tickInner = point(on: center, radius: arcRadius - 3, angle: mid)
                var delayTick = Path()
                delayTick.move(to: tickInner)
                delayTick.addLine(to: tickOuter)
                context.stroke(
                    delayTick,
                    with: .color(DialPalette.railwayRed.opacity(0.7)),
                    lineWidth: 1
                )
            }
        }
    }

    // MARK: - Marks + Isotype

    private func drawIntakeMarks(context: inout GraphicsContext, center: CGPoint, radius: CGFloat) {
        let markOrbit = radius - DialMetrics.tickHour - DialMetrics.markRadius
        for intake in dial.intakes {
            let angle = dayAngle(intake.dayFraction())
            let pos = point(on: center, radius: markOrbit, angle: angle)
            let selected = selection == .intake(intake.id)
            let plate = CGRect(
                x: pos.x - DialMetrics.markRadius,
                y: pos.y - DialMetrics.markRadius,
                width: DialMetrics.markRadius * 2,
                height: DialMetrics.markRadius * 2
            )
            context.fill(Path(ellipseIn: plate), with: .color(DialPalette.dial))
            context.stroke(
                Path(ellipseIn: plate),
                with: .color(selected ? DialPalette.railwayRed : DialPalette.mealBlue),
                lineWidth: selected ? 1.75 : 1.1
            )
            drawIsotype(
                kind: intake.kind,
                context: &context,
                in: plate.insetBy(dx: 3, dy: 3),
                color: DialPalette.mealBlue
            )
        }
    }

    private func drawSignalMarks(context: inout GraphicsContext, center: CGPoint, radius: CGFloat) {
        let markOrbit = radius - DialMetrics.tickHour - DialMetrics.markRadius
        for signal in dial.signals {
            let angle = dayAngle(signal.dayFraction())
            let pos = point(on: center, radius: markOrbit, angle: angle)
            let selected = selection == .signal(signal.id)
            let half = DialMetrics.markRadius * 0.85
            let rect = CGRect(x: pos.x - half, y: pos.y - half, width: half * 2, height: half * 2)
            var diamond = Path()
            diamond.move(to: CGPoint(x: rect.midX, y: rect.minY))
            diamond.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            diamond.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
            diamond.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
            diamond.closeSubpath()
            context.fill(diamond, with: .color(DialPalette.dial))
            context.stroke(
                diamond,
                with: .color(selected ? DialPalette.railwayRed : DialPalette.symptomBrick),
                lineWidth: selected ? 1.75 : 1.1
            )
            drawSignalGlyph(
                kind: signal.kind,
                context: &context,
                in: rect.insetBy(dx: 4, dy: 4),
                color: DialPalette.symptomBrick
            )
        }
    }

    private func drawIsotype(
        kind: IntakeKind,
        context: inout GraphicsContext,
        in rect: CGRect,
        color: Color
    ) {
        switch kind {
        case .breakfast:
            drawSunIsotype(context: &context, in: rect, color: color)
        case .lunch:
            drawPlateIsotype(context: &context, in: rect, color: color)
        case .dinner:
            drawBowlIsotype(context: &context, in: rect, color: color)
        case .snack:
            drawDotIsotype(context: &context, in: rect, color: color)
        case .drink:
            drawCupIsotype(context: &context, in: rect, color: color)
        }
    }

    private func drawSunIsotype(context: inout GraphicsContext, in rect: CGRect, color: Color) {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let r = rect.width * 0.18
        context.fill(
            Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)),
            with: .color(color)
        )
        for i in 0..<8 {
            let angle = Double(i) * .pi / 4
            var ray = Path()
            ray.move(to: CGPoint(
                x: center.x + cos(angle) * r * 1.35,
                y: center.y + sin(angle) * r * 1.35
            ))
            ray.addLine(to: CGPoint(
                x: center.x + cos(angle) * r * 2.15,
                y: center.y + sin(angle) * r * 2.15
            ))
            context.stroke(ray, with: .color(color), lineWidth: 1.1)
        }
    }

    private func drawPlateIsotype(context: inout GraphicsContext, in rect: CGRect, color: Color) {
        context.stroke(
            Path(ellipseIn: rect.insetBy(dx: rect.width * 0.06, dy: rect.height * 0.18)),
            with: .color(color),
            lineWidth: 1.2
        )
        context.stroke(
            Path(ellipseIn: rect.insetBy(dx: rect.width * 0.2, dy: rect.height * 0.3)),
            with: .color(color),
            lineWidth: 0.9
        )
    }

    private func drawBowlIsotype(context: inout GraphicsContext, in rect: CGRect, color: Color) {
        var bowl = Path()
        bowl.move(to: CGPoint(x: rect.minX + rect.width * 0.12, y: rect.midY))
        bowl.addQuadCurve(
            to: CGPoint(x: rect.maxX - rect.width * 0.12, y: rect.midY),
            control: CGPoint(x: rect.midX, y: rect.maxY - rect.height * 0.05)
        )
        context.stroke(bowl, with: .color(color), lineWidth: 1.2)
        var rim = Path()
        rim.move(to: CGPoint(x: rect.minX + rect.width * 0.1, y: rect.midY))
        rim.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.1, y: rect.midY))
        context.stroke(rim, with: .color(color), lineWidth: 1)
    }

    private func drawDotIsotype(context: inout GraphicsContext, in rect: CGRect, color: Color) {
        let r = rect.width * 0.22
        context.fill(
            Path(ellipseIn: CGRect(x: rect.midX - r, y: rect.midY - r, width: r * 2, height: r * 2)),
            with: .color(color)
        )
    }

    private func drawCupIsotype(context: inout GraphicsContext, in rect: CGRect, color: Color) {
        var cup = Path()
        let left = rect.minX + rect.width * 0.18
        let right = rect.maxX - rect.width * 0.32
        let top = rect.minY + rect.height * 0.12
        let bottom = rect.maxY - rect.height * 0.1
        cup.move(to: CGPoint(x: left, y: top))
        cup.addLine(to: CGPoint(x: left + rect.width * 0.05, y: bottom))
        cup.addLine(to: CGPoint(x: right, y: bottom))
        cup.addLine(to: CGPoint(x: right + rect.width * 0.04, y: top))
        cup.closeSubpath()
        context.stroke(cup, with: .color(color), lineWidth: 1.15)
        var handle = Path()
        handle.addArc(
            center: CGPoint(x: right + rect.width * 0.12, y: rect.midY),
            radius: rect.width * 0.11,
            startAngle: .degrees(-55),
            endAngle: .degrees(55),
            clockwise: false
        )
        context.stroke(handle, with: .color(color), lineWidth: 1.15)
    }

    private func drawSignalGlyph(
        kind: SignalKind,
        context: inout GraphicsContext,
        in rect: CGRect,
        color: Color
    ) {
        switch kind {
        case .pain:
            var cross = Path()
            cross.move(to: CGPoint(x: rect.minX, y: rect.midY))
            cross.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            cross.move(to: CGPoint(x: rect.midX, y: rect.minY))
            cross.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
            context.stroke(cross, with: .color(color), lineWidth: 1.2)
        case .nausea:
            var wave = Path()
            wave.move(to: CGPoint(x: rect.minX, y: rect.midY))
            wave.addQuadCurve(
                to: CGPoint(x: rect.midX, y: rect.midY),
                control: CGPoint(x: rect.minX + rect.width * 0.25, y: rect.minY)
            )
            wave.addQuadCurve(
                to: CGPoint(x: rect.maxX, y: rect.midY),
                control: CGPoint(x: rect.midX + rect.width * 0.25, y: rect.maxY)
            )
            context.stroke(wave, with: .color(color), lineWidth: 1.2)
        case .fatigue:
            context.stroke(
                Path(ellipseIn: rect.insetBy(dx: 1, dy: 1)),
                with: .color(color),
                lineWidth: 1.1
            )
        case .headache:
            var chevron = Path()
            chevron.move(to: CGPoint(x: rect.minX, y: rect.maxY - 1))
            chevron.addLine(to: CGPoint(x: rect.midX, y: rect.minY + 1))
            chevron.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - 1))
            context.stroke(chevron, with: .color(color), lineWidth: 1.2)
        case .bloating:
            context.fill(
                Path(ellipseIn: rect.insetBy(dx: rect.width * 0.15, dy: rect.height * 0.25)),
                with: .color(color.opacity(0.85))
            )
        case .other:
            let r = min(rect.width, rect.height) * 0.2
            context.fill(
                Path(ellipseIn: CGRect(x: rect.midX - r, y: rect.midY - r, width: r * 2, height: r * 2)),
                with: .color(color)
            )
        }
    }

    // MARK: - Interaction

    private func markHitTargets(size: CGFloat, radius: CGFloat) -> some View {
        let center = CGPoint(x: size / 2, y: size / 2)
        let markOrbit = radius - DialMetrics.tickHour - DialMetrics.markRadius
        return ZStack {
            ForEach(dial.intakes) { intake in
                let angle = dayAngle(intake.dayFraction())
                let pos = point(on: center, radius: markOrbit, angle: angle)
                Button {
                    selection = .intake(intake.id)
                } label: {
                    Circle()
                        .fill(Color.clear)
                        .frame(width: 28, height: 28)
                }
                .position(pos)
                .buttonStyle(.plain)
                .accessibilityLabel(intake.kind.label)
            }
            ForEach(dial.signals) { signal in
                let angle = dayAngle(signal.dayFraction())
                let pos = point(on: center, radius: markOrbit, angle: angle)
                Button {
                    selection = .signal(signal.id)
                } label: {
                    Circle()
                        .fill(Color.clear)
                        .frame(width: 28, height: 28)
                }
                .position(pos)
                .buttonStyle(.plain)
                .accessibilityLabel(signal.kind.label)
            }
            ForEach(dial.links) { link in
                if let mid = linkMidpoint(link, center: center, radius: radius) {
                    Button {
                        selection = .link(link.id)
                    } label: {
                        Circle()
                            .fill(Color.clear)
                            .frame(width: 24, height: 24)
                    }
                    .position(mid)
                    .buttonStyle(.plain)
                    .accessibilityLabel("Correlation, \(link.delayMinutes) minutes")
                }
            }
        }
        .frame(width: size, height: size)
    }

    private func linkMidpoint(_ link: ArcLink, center: CGPoint, radius: CGFloat) -> CGPoint? {
        let intakeByID = Dictionary(uniqueKeysWithValues: dial.intakes.map { ($0.id, $0) })
        let signalByID = Dictionary(uniqueKeysWithValues: dial.signals.map { ($0.id, $0) })
        guard let intake = intakeByID[link.intakeID],
              let signal = signalByID[link.signalID] else { return nil }
        let start = dayAngle(intake.dayFraction())
        let end = dayAngle(signal.dayFraction())
        let mid = Angle.degrees(start.degrees + angularDelta(from: start, to: end) * 0.5)
        let arcRadius = radius * (0.48 + link.strength * 0.28)
        return point(on: center, radius: arcRadius, angle: mid)
    }

    // MARK: - Geometry helpers

    private func dayAngle(_ fraction: Double) -> Angle {
        .degrees(fraction * 360 - 90)
    }

    private func angularDelta(from start: Angle, to end: Angle) -> Double {
        var delta = end.degrees - start.degrees
        while delta < 0 { delta += 360 }
        while delta >= 360 { delta -= 360 }
        return delta == 0 ? 360 : delta
    }

    private func point(on center: CGPoint, radius: CGFloat, angle: Angle) -> CGPoint {
        CGPoint(
            x: center.x + cos(angle.radians) * radius,
            y: center.y + sin(angle.radians) * radius
        )
    }

    private func startArcAnimation() {
        arcProgress = 0
        withAnimation(DialMotion.arcDraw(reduceMotion: reduceMotion)) {
            arcProgress = 1
        }
    }

    private var accessibilitySummary: String {
        "\(dial.intakes.count) intakes, \(dial.signals.count) signals, \(dial.links.count) links"
    }
}

// MARK: - Hilfiker hands

/// Railway hands driven by ``DialMotion``; Reduce Motion jumps without sweep easing.
struct DialHilfikerHandsView: View {
    let date: Date
    let radius: CGFloat
    let reduceMotion: Bool

    var body: some View {
        let secondAngle = DialMotion.hilfikerSecondAngle(at: date)
        let minuteAngle = DialMotion.minuteAngle(at: date)
        let hourAngle = DialMotion.hourAngle(at: date)

        ZStack {
            hand(
                length: DialMetrics.hourHandLength,
                angle: hourAngle,
                width: 3.2,
                color: DialPalette.railwayBlack
            )
            hand(
                length: DialMetrics.minuteHandLength,
                angle: minuteAngle,
                width: 2.2,
                color: DialPalette.railwayBlack
            )
            // Counterweight stub behind the red second hand.
            Capsule()
                .fill(DialPalette.railwayRed)
                .frame(width: 1.4, height: radius * 0.1)
                .offset(y: radius * 0.06)
                .rotationEffect(secondAngle)
            hand(
                length: DialMetrics.secondHandLength,
                angle: secondAngle,
                width: 1.15,
                color: DialPalette.railwayRed
            )
            Circle()
                .fill(DialPalette.railwayRed)
                .frame(width: 7, height: 7)
            Circle()
                .fill(DialPalette.dial)
                .frame(width: 2.5, height: 2.5)
        }
        .frame(width: radius * 2, height: radius * 2)
        .animation(DialMotion.secondHand(reduceMotion: reduceMotion), value: secondAngle.degrees)
        .animation(DialMotion.minuteStep(reduceMotion: reduceMotion), value: minuteAngle.degrees)
    }

    private func hand(length: CGFloat, angle: Angle, width: CGFloat, color: Color) -> some View {
        Capsule()
            .fill(color)
            .frame(width: width, height: radius * length)
            .offset(y: -radius * length / 2)
            .rotationEffect(angle)
    }
}

#Preview("Dial clock") {
    DialClockView(
        dial: DayDial(
            day: .now,
            intakes: [
                Intake(kind: .breakfast, recordedAt: Date().addingTimeInterval(-28_800)),
                Intake(kind: .lunch, recordedAt: Date().addingTimeInterval(-14_400))
            ],
            signals: [
                Signal(kind: .bloating, severity: 3, recordedAt: Date().addingTimeInterval(-10_800))
            ],
            links: []
        ),
        interactive: true
    )
    .padding()
    .dialGround()
}
