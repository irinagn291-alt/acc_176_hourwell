import SwiftUI

struct TriggerLibraryView: View {
    @Bindable var viewModel: TriggerLibraryViewModel
    let coordinator: DialCoordinator

    var body: some View {
        Group {
            if viewModel.isLoading {
                ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if viewModel.triggers.isEmpty {
                DialEmptyState(
                    title: "No likely triggers",
                    detail: "Repeated intake → signal patterns will appear here.",
                    art: .signal
                )
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(viewModel.triggers, id: \.self) { trigger in
                            Button {
                                coordinator.openTriggerDetail(trigger)
                            } label: {
                                HStack(spacing: 12) {
                                    DialIsotype(kind: trigger.intakeKind, size: 22)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("\(trigger.intakeKind.label) → \(trigger.signalKind.label)")
                                            .font(DialType.label(15, weight: .medium))
                                            .foregroundStyle(DialPalette.railwayBlack)
                                        Text(String(format: "avg %.0f min · ×%d", trigger.averageDelayMinutes, trigger.occurrenceCount))
                                            .font(DialType.time(11))
                                            .foregroundStyle(DialPalette.labelDim)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundStyle(DialPalette.labelFaint)
                                }
                                .padding(.vertical, 14)
                            }
                            .buttonStyle(.plain)
                            Rectangle()
                                .fill(DialPalette.dialGrey)
                                .frame(height: DialMetrics.hairline)
                        }

                        Text(DialDisclaimer.text)
                            .font(DialType.caption())
                            .foregroundStyle(DialPalette.labelFaint)
                            .padding(.top, DialMetrics.sectionSpacing)
                    }
                    .padding(DialMetrics.contentPadding)
                }
            }
        }
        .dialGround()
        .navigationTitle("Trigger library")
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.load() }
        .refreshable { await viewModel.load() }
    }
}

struct TriggerDetailView: View {
    let trigger: TrendSnapshot.TriggerCandidate

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DialMetrics.sectionSpacing) {
                HStack(spacing: 16) {
                    DialIsotype(kind: trigger.intakeKind, size: 36)
                    Image("DialSignalIsotype")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 48, height: 48)
                }
                .frame(maxWidth: .infinity)

                Text("\(trigger.intakeKind.label) → \(trigger.signalKind.label)")
                    .font(DialType.title(22))
                    .foregroundStyle(DialPalette.railwayBlack)

                metric(title: "Occurrences", value: "\(trigger.occurrenceCount)")
                metric(
                    title: "Average delay",
                    value: String(format: "%.0f min", trigger.averageDelayMinutes)
                )

                Text("Observational only — a repeated lag is not proof of causation.")
                    .font(DialType.label(13))
                    .foregroundStyle(DialPalette.labelDim)

                Text(DialDisclaimer.text)
                    .font(DialType.caption())
                    .foregroundStyle(DialPalette.labelFaint)
            }
            .padding(DialMetrics.contentPadding)
        }
        .dialGround()
        .navigationTitle("Trigger")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func metric(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title.uppercased())
                .font(DialType.caption(10))
                .tracking(1.2)
                .foregroundStyle(DialPalette.labelDim)
            Text(value)
                .font(DialType.time(28))
                .foregroundStyle(DialPalette.railwayBlack)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(Rectangle().stroke(DialPalette.dialGrey, lineWidth: DialMetrics.hairline))
    }
}
