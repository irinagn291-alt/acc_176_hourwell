import SwiftUI

struct MarkDetailView: View {
    @Bindable var viewModel: MarkDetailViewModel
    let onFinished: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DialMetrics.sectionSpacing) {
                if viewModel.isLoading {
                    ProgressView().frame(maxWidth: .infinity, minHeight: 120)
                } else if let intake = viewModel.intake {
                    intakeHeader(intake)
                    portionEditor
                    noteEditor
                } else if let signal = viewModel.signal {
                    signalHeader(signal)
                    severityEditor
                    noteEditor
                } else if let error = viewModel.errorMessage {
                    Text(error)
                        .font(DialType.label())
                        .foregroundStyle(DialPalette.railwayRed)
                }

                arcsSection

                Button("Save changes") {
                    Task { await viewModel.saveEdits() }
                }
                .font(DialType.label(15, weight: .medium))
                .foregroundStyle(DialPalette.mealBlue)

                Button("Delete", role: .destructive) {
                    Task {
                        await viewModel.delete()
                        if viewModel.didDelete { onFinished() }
                    }
                }
                .font(DialType.label(15))
                .foregroundStyle(DialPalette.railwayRed)

                Text(DialDisclaimer.text)
                    .font(DialType.caption())
                    .foregroundStyle(DialPalette.labelFaint)
            }
            .padding(DialMetrics.contentPadding)
        }
        .dialGround()
        .navigationTitle("Mark detail")
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.load() }
    }

    private func intakeHeader(_ intake: Intake) -> some View {
        HStack(spacing: 14) {
            Image("DialMealIsotype")
                .resizable()
                .scaledToFit()
                .frame(width: 56, height: 56)
            VStack(alignment: .leading, spacing: 4) {
                Text(intake.kind.label)
                    .font(DialType.title(22))
                    .foregroundStyle(DialPalette.mealBlue)
                Text(intake.recordedAt, style: .date)
                    .font(DialType.caption())
                    .foregroundStyle(DialPalette.labelDim)
                Text(intake.recordedAt, style: .time)
                    .font(DialType.time(14))
                    .foregroundStyle(DialPalette.railwayBlack)
            }
        }
    }

    private func signalHeader(_ signal: Signal) -> some View {
        HStack(spacing: 14) {
            Image("DialSignalIsotype")
                .resizable()
                .scaledToFit()
                .frame(width: 56, height: 56)
            VStack(alignment: .leading, spacing: 4) {
                Text(signal.kind.label)
                    .font(DialType.title(22))
                    .foregroundStyle(DialPalette.symptomBrick)
                Text(signal.recordedAt, style: .date)
                    .font(DialType.caption())
                    .foregroundStyle(DialPalette.labelDim)
                Text(signal.recordedAt, style: .time)
                    .font(DialType.time(14))
                    .foregroundStyle(DialPalette.railwayBlack)
            }
        }
    }

    private var portionEditor: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("PORTION")
                .font(DialType.caption(10))
                .tracking(1.2)
                .foregroundStyle(DialPalette.labelDim)
            HStack(spacing: 0) {
                ForEach(IntakePortion.allCases) { portion in
                    Button {
                        viewModel.editPortion = portion
                    } label: {
                        Text(portion.label)
                            .font(DialType.time(12))
                            .foregroundStyle(
                                viewModel.editPortion == portion
                                    ? DialPalette.dial
                                    : DialPalette.railwayBlack
                            )
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(
                                viewModel.editPortion == portion
                                    ? DialPalette.railwayBlack
                                    : Color.clear
                            )
                            .overlay(
                                Rectangle()
                                    .stroke(DialPalette.railwayBlack, lineWidth: DialMetrics.hairline)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var severityEditor: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("SEVERITY")
                .font(DialType.caption(10))
                .tracking(1.2)
                .foregroundStyle(DialPalette.labelDim)
            HStack(spacing: 0) {
                ForEach(1...5, id: \.self) { level in
                    Button {
                        viewModel.editSeverity = level
                    } label: {
                        Text("\(level)")
                            .font(DialType.time(14))
                            .foregroundStyle(
                                viewModel.editSeverity == level
                                    ? DialPalette.dial
                                    : DialPalette.railwayBlack
                            )
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(
                                viewModel.editSeverity == level
                                    ? DialPalette.symptomBrick
                                    : Color.clear
                            )
                            .overlay(
                                Rectangle()
                                    .stroke(DialPalette.symptomBrick, lineWidth: DialMetrics.hairline)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var noteEditor: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("NOTE")
                .font(DialType.caption(10))
                .tracking(1.2)
                .foregroundStyle(DialPalette.labelDim)
            TextField("Note", text: $viewModel.editNote, axis: .vertical)
                .font(DialType.label(14))
                .lineLimit(2...5)
                .padding(10)
                .overlay(Rectangle().stroke(DialPalette.dialGrey, lineWidth: DialMetrics.hairline))
        }
    }

    private var arcsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("LINKED ARCS")
                .font(DialType.caption(10))
                .tracking(1.2)
                .foregroundStyle(DialPalette.labelDim)
            if viewModel.linkedArcs.isEmpty {
                Text("No correlation arcs for this mark.")
                    .font(DialType.label())
                    .foregroundStyle(DialPalette.labelDim)
            } else {
                ForEach(viewModel.linkedArcs) { link in
                    HStack {
                        Text("\(viewModel.intakeLabel(for: link.intakeID)) → \(viewModel.signalLabel(for: link.signalID))")
                            .font(DialType.label(14))
                            .foregroundStyle(DialPalette.railwayBlack)
                        Spacer()
                        Text("\(link.delayMinutes) min")
                            .font(DialType.time(12))
                            .foregroundStyle(DialPalette.labelDim)
                    }
                    .padding(.vertical, 6)
                }
            }
        }
    }
}
