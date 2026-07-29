import SwiftUI

struct TodayView: View {
    @Bindable var viewModel: TodayViewModel
    let coordinator: DialCoordinator

    @State private var intakeKinds: Set<IntakeKind> = Set(IntakeKind.allCases)
    @State private var signalKinds: Set<SignalKind> = Set(SignalKind.allCases)

    var body: some View {
        ScrollView {
            VStack(spacing: DialMetrics.sectionSpacing) {
                dayHeader

                if let dial = viewModel.dial {
                    DialClockView(
                        dial: dial,
                        showHands: true,
                        animateArcs: true,
                        interactive: true,
                        selection: $viewModel.selection
                    )
                    .frame(maxWidth: 420)
                    .padding(.vertical, 4)

                    DialInsightsPanel(
                        dial: dial,
                        selection: viewModel.selection,
                        onSelectLink: { viewModel.selection = .link($0) },
                        onClearSelection: { viewModel.selection = nil }
                    )
                } else if viewModel.isLoading {
                    ProgressView()
                        .frame(height: 280)
                } else {
                    DialEmptyState(
                        title: "Empty dial",
                        detail: "Quick-log a meal or signal to place marks on today's face.",
                        art: .meal
                    )
                    .frame(height: 220)
                }

                intakeSection
                signalSection

                Text(DialDisclaimer.text)
                    .font(DialType.caption())
                    .foregroundStyle(DialPalette.labelFaint)
                    .multilineTextAlignment(.center)
                    .padding(.top, 4)
            }
            .padding(DialMetrics.contentPadding)
        }
        .dialGround()
        .navigationTitle("Today")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    coordinator.presentQuickLogMeal()
                } label: {
                    Image(systemName: "fork.knife")
                }
                .accessibilityLabel("Quick log meal")

                Button {
                    coordinator.presentQuickLogSignal()
                } label: {
                    Image(systemName: "waveform.path.ecg")
                }
                .accessibilityLabel("Quick log signal")
            }
        }
        .overlay(alignment: .bottomTrailing) {
            Menu {
                Button("Log meal") { coordinator.presentQuickLogMeal() }
                Button("Log signal") { coordinator.presentQuickLogSignal() }
                Button("Compare days") { coordinator.openDayCompare() }
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(DialPalette.dial)
                    .frame(width: 52, height: 52)
                    .background(DialPalette.railwayRed)
            }
            .padding(DialMetrics.contentPadding)
            .accessibilityLabel("Quick actions")
        }
        .task {
            intakeKinds = await viewModel.trackedIntakeKinds()
            signalKinds = await viewModel.trackedSignalKinds()
            await viewModel.load()
        }
        .refreshable { await viewModel.load() }
        .onChange(of: coordinator.sheet) { _, newValue in
            if newValue == nil {
                Task { await viewModel.load() }
            }
        }
    }

    private var dayHeader: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Hourwell")
                    .font(DialType.title(22))
                    .foregroundStyle(DialPalette.railwayBlack)
                Text("24-hour dial")
                    .font(DialType.caption())
                    .foregroundStyle(DialPalette.labelDim)
            }
            Spacer()
            DatePicker(
                "",
                selection: $viewModel.selectedDay,
                displayedComponents: .date
            )
            .labelsHidden()
            .font(DialType.time(13))
            .onChange(of: viewModel.selectedDay) { _, _ in
                viewModel.selection = nil
                Task { await viewModel.load() }
            }
        }
    }

    private var intakeSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("Log intake", accent: DialPalette.mealBlue)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 72))], spacing: 10) {
                ForEach(IntakeKind.allCases.filter { intakeKinds.contains($0) }) { kind in
                    Button {
                        Task { await viewModel.logIntake(kind: kind) }
                    } label: {
                        VStack(spacing: 6) {
                            DialIsotype(kind: kind)
                            Text(kind.label)
                                .font(DialType.caption())
                                .foregroundStyle(DialPalette.mealBlue)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(DialPalette.dial.opacity(0.7))
                        .overlay(
                            Rectangle()
                                .stroke(DialPalette.mealBlue.opacity(0.45), lineWidth: DialMetrics.hairline)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var signalSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("Log signal", accent: DialPalette.symptomBrick)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 88))], spacing: 8) {
                ForEach(SignalKind.allCases.filter { signalKinds.contains($0) }) { kind in
                    Button {
                        Task { await viewModel.logSignal(kind: kind, severity: 3) }
                    } label: {
                        Text(kind.label)
                            .font(DialType.label(13))
                            .foregroundStyle(DialPalette.symptomBrick)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(DialPalette.dial.opacity(0.7))
                            .overlay(
                                Rectangle()
                                    .stroke(DialPalette.symptomBrick.opacity(0.45), lineWidth: DialMetrics.hairline)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func sectionTitle(_ text: String, accent: Color) -> some View {
        HStack(spacing: 8) {
            Rectangle()
                .fill(accent)
                .frame(width: 3, height: 14)
            Text(text)
                .font(DialType.title(17))
                .foregroundStyle(DialPalette.railwayBlack)
        }
    }
}

#Preview {
    NavigationStack {
        TodayView(viewModel: DialContainer.preview().makeTodayViewModel(), coordinator: DialCoordinator())
    }
}
