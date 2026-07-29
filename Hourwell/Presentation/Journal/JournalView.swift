import SwiftUI

struct JournalView: View {
    @Bindable var viewModel: JournalViewModel
    let coordinator: DialCoordinator

    var body: some View {
        Group {
            if viewModel.isEmpty && !viewModel.isLoading {
                DialEmptyState(
                    title: "No entries yet",
                    detail: "Log an intake or signal on the Today tab.",
                    art: .meal
                )
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: DialMetrics.sectionSpacing) {
                        filterBar

                        if viewModel.filteredIsEmpty {
                            DialEmptyState(
                                title: "No matches",
                                detail: "Try another search or filter scope.",
                                art: .signal
                            )
                            .frame(height: 180)
                        } else {
                            if !viewModel.filteredIntakes.isEmpty {
                                ledgerSection(title: "Intakes", accent: DialPalette.mealBlue) {
                                    ForEach(viewModel.filteredIntakes) { intake in
                                        Button {
                                            coordinator.openMarkDetailIntake(intake.id)
                                        } label: {
                                            JournalIntakeRow(intake: intake)
                                        }
                                        .buttonStyle(.plain)
                                        .contextMenu {
                                            Button("Delete", role: .destructive) {
                                                Task { await viewModel.removeIntake(intake) }
                                            }
                                        }
                                        ledgerRule
                                    }
                                }
                            }
                            if !viewModel.filteredSignals.isEmpty {
                                ledgerSection(title: "Signals", accent: DialPalette.symptomBrick) {
                                    ForEach(viewModel.filteredSignals) { signal in
                                        Button {
                                            coordinator.openMarkDetailSignal(signal.id)
                                        } label: {
                                            JournalSignalRow(signal: signal)
                                        }
                                        .buttonStyle(.plain)
                                        .contextMenu {
                                            Button("Delete", role: .destructive) {
                                                Task { await viewModel.removeSignal(signal) }
                                            }
                                        }
                                        ledgerRule
                                    }
                                }
                            }
                        }
                    }
                    .padding(DialMetrics.contentPadding)
                }
            }
        }
        .dialGround()
        .navigationTitle("Journal")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $viewModel.searchQuery, prompt: "Search journal")
        .task { await viewModel.load() }
        .refreshable { await viewModel.load() }
    }

    private var filterBar: some View {
        HStack(spacing: 0) {
            ForEach(JournalFilterScope.allCases, id: \.self) { scope in
                Button {
                    viewModel.scope = scope
                } label: {
                    Text(scope.label)
                        .font(DialType.time(12))
                        .foregroundStyle(
                            viewModel.scope == scope ? DialPalette.dial : DialPalette.railwayBlack
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            viewModel.scope == scope ? DialPalette.railwayBlack : Color.clear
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

    private func ledgerSection<Content: View>(
        title: String,
        accent: Color,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Rectangle()
                    .fill(accent)
                    .frame(width: 3, height: 14)
                Text(title)
                    .font(DialType.title(17))
                    .foregroundStyle(DialPalette.railwayBlack)
            }
            .padding(.bottom, 10)
            Rectangle()
                .fill(DialPalette.railwayBlack)
                .frame(height: DialMetrics.hairline)
            content()
        }
    }

    private var ledgerRule: some View {
        Rectangle()
            .fill(DialPalette.dialGrey)
            .frame(height: DialMetrics.hairline)
    }
}

private struct JournalIntakeRow: View {
    let intake: Intake

    var body: some View {
        HStack(spacing: 12) {
            DialIsotype(kind: intake.kind, size: 22)
            VStack(alignment: .leading, spacing: 2) {
                Text(intake.kind.label)
                    .font(DialType.label(15, weight: .medium))
                    .foregroundStyle(DialPalette.mealBlue)
                Text(intake.portion.label)
                    .font(DialType.caption())
                    .foregroundStyle(DialPalette.labelDim)
                if !intake.note.isEmpty {
                    Text(intake.note)
                        .font(DialType.caption())
                        .foregroundStyle(DialPalette.labelDim)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(intake.recordedAt, style: .time)
                    .font(DialType.time(14))
                    .foregroundStyle(DialPalette.railwayBlack)
                Text(intake.recordedAt, style: .date)
                    .font(DialType.caption())
                    .foregroundStyle(DialPalette.labelFaint)
            }
        }
        .padding(.vertical, 12)
    }
}

private struct JournalSignalRow: View {
    let signal: Signal

    var body: some View {
        HStack(spacing: 12) {
            severityPips
            VStack(alignment: .leading, spacing: 2) {
                Text(signal.kind.label)
                    .font(DialType.label(15, weight: .medium))
                    .foregroundStyle(DialPalette.symptomBrick)
                Text("Severity \(signal.severity)")
                    .font(DialType.caption())
                    .foregroundStyle(DialPalette.labelDim)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(signal.recordedAt, style: .time)
                    .font(DialType.time(14))
                    .foregroundStyle(DialPalette.railwayBlack)
                Text(signal.recordedAt, style: .date)
                    .font(DialType.caption())
                    .foregroundStyle(DialPalette.labelFaint)
            }
        }
        .padding(.vertical, 12)
    }

    private var severityPips: some View {
        HStack(spacing: 3) {
            ForEach(1...5, id: \.self) { level in
                Rectangle()
                    .fill(level <= signal.severity ? DialPalette.symptomBrick : DialPalette.dialGrey)
                    .frame(width: 3, height: CGFloat(6 + level * 2))
            }
        }
        .frame(width: 22)
    }
}

#Preview {
    NavigationStack {
        JournalView(viewModel: DialContainer.preview().makeJournalViewModel(), coordinator: DialCoordinator())
    }
}
