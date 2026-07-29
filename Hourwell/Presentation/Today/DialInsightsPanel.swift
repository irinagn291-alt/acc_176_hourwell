import SwiftUI

/// Correlation insights beneath the hero dial: delay arcs explained, triggers, mark detail.
struct DialInsightsPanel: View {
    let dial: DayDial
    let selection: DialMarkSelection?
    let onSelectLink: (UUID) -> Void
    let onClearSelection: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            header
            if let selection {
                detail(for: selection)
            } else {
                emptyPrompt
            }
            if !dial.links.isEmpty {
                Divider().overlay(DialPalette.dialGrey)
                linksList
            }
            triggersBlock
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(DialPalette.dial)
        .overlay(Rectangle().stroke(DialPalette.railwayBlack, lineWidth: DialMetrics.hairline))
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("Correlations")
                .font(DialType.title(17))
                .foregroundStyle(DialPalette.railwayBlack)
            Spacer()
            Text("0–6 h window")
                .font(DialType.time(11))
                .foregroundStyle(DialPalette.labelDim)
        }
    }

    private var emptyPrompt: some View {
        Text("Tap a meal mark, symptom diamond, or delay tick on the dial. Arcs draw from intake to signal when the delay is within six hours.")
            .font(DialType.label(13))
            .foregroundStyle(DialPalette.labelDim)
            .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private func detail(for selection: DialMarkSelection) -> some View {
        switch selection {
        case .intake(let id):
            if let intake = dial.intakes.first(where: { $0.id == id }) {
                markDetail(
                    title: intake.kind.label,
                    subtitle: "Intake",
                    time: intake.recordedAt,
                    accent: DialPalette.mealBlue,
                    note: intake.note,
                    trailing: {
                        DialIsotype(kind: intake.kind, size: 22)
                    }
                )
                linkedSignals(forIntake: id)
            }
        case .signal(let id):
            if let signal = dial.signals.first(where: { $0.id == id }) {
                markDetail(
                    title: signal.kind.label,
                    subtitle: "Signal · severity \(signal.severity)",
                    time: signal.recordedAt,
                    accent: DialPalette.symptomBrick,
                    note: signal.note,
                    trailing: { EmptyView() }
                )
                linkedIntakes(forSignal: id)
            }
        case .link(let id):
            if let link = dial.links.first(where: { $0.id == id }) {
                linkDetail(link)
            }
        }
    }

    private func markDetail<Trailing: View>(
        title: String,
        subtitle: String,
        time: Date,
        accent: Color,
        note: String,
        @ViewBuilder trailing: () -> Trailing
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center, spacing: 10) {
                trailing()
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(DialType.label(15, weight: .medium))
                        .foregroundStyle(accent)
                    Text(subtitle)
                        .font(DialType.caption())
                        .foregroundStyle(DialPalette.labelDim)
                }
                Spacer()
                Text(time, style: .time)
                    .font(DialType.time(14))
                    .foregroundStyle(DialPalette.railwayBlack)
                Button("Clear", action: onClearSelection)
                    .font(DialType.caption())
                    .foregroundStyle(DialPalette.railwayRed)
            }
            if !note.isEmpty {
                Text(note)
                    .font(DialType.label(13))
                    .foregroundStyle(DialPalette.labelDim)
            }
        }
    }

    private func linkDetail(_ link: ArcLink) -> some View {
        let intake = dial.intakes.first { $0.id == link.intakeID }
        let signal = dial.signals.first { $0.id == link.signalID }
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Delay arc")
                    .font(DialType.label(15, weight: .medium))
                    .foregroundStyle(DialPalette.railwayBlack)
                Spacer()
                Text("\(link.delayMinutes) min")
                    .font(DialType.time(16))
                    .foregroundStyle(DialPalette.railwayRed)
                Button("Clear", action: onClearSelection)
                    .font(DialType.caption())
                    .foregroundStyle(DialPalette.railwayRed)
            }
            HStack(spacing: 8) {
                if let intake {
                    DialIsotype(kind: intake.kind, size: 18)
                    Text(intake.kind.label)
                        .font(DialType.label(13))
                        .foregroundStyle(DialPalette.mealBlue)
                }
                Text("→")
                    .font(DialType.label(13))
                    .foregroundStyle(DialPalette.labelFaint)
                if let signal {
                    Text(signal.kind.label)
                        .font(DialType.label(13))
                        .foregroundStyle(DialPalette.symptomBrick)
                }
            }
            Text("Strength \(Int((link.strength * 100).rounded()))%. Shorter delays and higher severity raise strength. Observational only.")
                .font(DialType.caption())
                .foregroundStyle(DialPalette.labelDim)
        }
    }

    private func linkedSignals(forIntake id: UUID) -> some View {
        let links = dial.links.filter { $0.intakeID == id }
        return Group {
            if links.isEmpty {
                Text("No signals within six hours of this intake.")
                    .font(DialType.caption())
                    .foregroundStyle(DialPalette.labelFaint)
            } else {
                ForEach(links) { link in
                    Button {
                        onSelectLink(link.id)
                    } label: {
                        linkRow(link)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func linkedIntakes(forSignal id: UUID) -> some View {
        let links = dial.links.filter { $0.signalID == id }
        return Group {
            if links.isEmpty {
                Text("No intakes within six hours before this signal.")
                    .font(DialType.caption())
                    .foregroundStyle(DialPalette.labelFaint)
            } else {
                ForEach(links) { link in
                    Button {
                        onSelectLink(link.id)
                    } label: {
                        linkRow(link)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var linksList: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Today's arcs")
                .font(DialType.caption())
                .foregroundStyle(DialPalette.labelDim)
            ForEach(dial.links) { link in
                Button {
                    onSelectLink(link.id)
                } label: {
                    linkRow(link)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func linkRow(_ link: ArcLink) -> some View {
        let intake = dial.intakes.first { $0.id == link.intakeID }
        let signal = dial.signals.first { $0.id == link.signalID }
        let highlighted = selection == .link(link.id)
        return HStack(spacing: 8) {
            Rectangle()
                .fill(DialPalette.railwayRed)
                .frame(width: 2, height: 18)
                .opacity(highlighted ? 1 : 0.35)
            if let intake {
                DialIsotype(kind: intake.kind, size: 14)
                Text(intake.kind.label)
                    .font(DialType.label(12))
                    .foregroundStyle(DialPalette.mealBlue)
            }
            Text("→")
                .font(DialType.caption())
                .foregroundStyle(DialPalette.labelFaint)
            if let signal {
                Text(signal.kind.label)
                    .font(DialType.label(12))
                    .foregroundStyle(DialPalette.symptomBrick)
            }
            Spacer()
            Text("\(link.delayMinutes)m")
                .font(DialType.time(12))
                .foregroundStyle(DialPalette.railwayBlack)
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 6)
        .background(highlighted ? DialPalette.dialGrey.opacity(0.55) : Color.clear)
    }

    @ViewBuilder
    private var triggersBlock: some View {
        let triggers = FindLikelyTriggersUseCase()(
            intakes: dial.intakes,
            signals: dial.signals,
            minimumOccurrences: 1
        )
        if !triggers.isEmpty {
            Divider().overlay(DialPalette.dialGrey)
            VStack(alignment: .leading, spacing: 6) {
                Text("Likely today")
                    .font(DialType.caption())
                    .foregroundStyle(DialPalette.labelDim)
                ForEach(triggers.prefix(3), id: \.self) { trigger in
                    HStack {
                        DialIsotype(kind: trigger.intakeKind, size: 14)
                        Text("\(trigger.intakeKind.label) → \(trigger.signalKind.label)")
                            .font(DialType.label(12))
                            .foregroundStyle(DialPalette.railwayBlack)
                        Spacer()
                        Text(String(format: "~%.0fm", trigger.averageDelayMinutes))
                            .font(DialType.time(11))
                            .foregroundStyle(DialPalette.labelDim)
                    }
                }
            }
        }
    }
}

#Preview {
    let intakes = [
        Intake(kind: .lunch, recordedAt: Date().addingTimeInterval(-10_800))
    ]
    let signals = [
        Signal(kind: .bloating, severity: 3, recordedAt: Date().addingTimeInterval(-7_200))
    ]
    let links = ComputeArcLinksUseCase()(intakes: intakes, signals: signals)
    DialInsightsPanel(
        dial: DayDial(day: .now, intakes: intakes, signals: signals, links: links),
        selection: links.first.map { .link($0.id) },
        onSelectLink: { _ in },
        onClearSelection: {}
    )
    .padding()
    .dialGround()
}
