import SwiftUI
import SwiftUICharts

struct TrendsView: View {
    @Bindable var viewModel: TrendsViewModel
    var coordinator: DialCoordinator?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DialMetrics.sectionSpacing) {
                if let snapshot = viewModel.snapshot {
                    delayReadout(snapshot)
                    dailyChart(snapshot)
                    delayLegend
                    triggersSection(snapshot)
                } else if viewModel.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity, minHeight: 200)
                } else {
                    DialEmptyState(
                        title: "No trend data",
                        detail: "Log entries over several days to see patterns.",
                        art: .signal
                    )
                    .frame(height: 200)
                }

                Text(DialDisclaimer.text)
                    .font(DialType.caption())
                    .foregroundStyle(DialPalette.labelFaint)
            }
            .padding(DialMetrics.contentPadding)
        }
        .dialGround()
        .navigationTitle("Trends")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Library") {
                    coordinator?.openTriggerLibrary()
                }
            }
        }
        .task { await viewModel.load() }
        .refreshable { await viewModel.load() }
    }

    private func delayReadout(_ snapshot: TrendSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Average delay")
                .font(DialType.caption())
                .foregroundStyle(DialPalette.labelDim)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(String(format: "%.0f", snapshot.averageDelayMinutes))
                    .font(DialType.time(36))
                    .foregroundStyle(DialPalette.railwayBlack)
                    .contentTransition(.numericText())
                Text("min")
                    .font(DialType.label(14))
                    .foregroundStyle(DialPalette.labelDim)
            }
            Text("Mean intake → signal lag across the last seven days.")
                .font(DialType.caption())
                .foregroundStyle(DialPalette.labelFaint)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(Rectangle().stroke(DialPalette.railwayBlack, lineWidth: DialMetrics.hairline))
    }

    private func dailyChart(_ snapshot: TrendSnapshot) -> some View {
        let values = snapshot.dailyCounts.map { Double($0.linkCount) }
        let labels = snapshot.dailyCounts.map { dayLabel($0.day) }
        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Rectangle()
                    .fill(DialPalette.mealBlue)
                    .frame(width: 3, height: 14)
                Text("Links per day")
                    .font(DialType.title(17))
                    .foregroundStyle(DialPalette.railwayBlack)
            }
            if values.isEmpty {
                Text("No links yet.")
                    .font(DialType.label())
                    .foregroundStyle(DialPalette.labelDim)
            } else {
                AxisLabels {
                    ChartGrid {
                        BarChart()
                            .chartData(values)
                            .chartStyle(
                                ChartStyle(
                                    backgroundColor: Color(DialPalette.dial),
                                    foregroundColor: ColorGradient(
                                        Color(DialPalette.mealBlue),
                                        Color(DialPalette.mealBlue)
                                    )
                                )
                            )
                    }
                    .chartGridLines(horizontal: 4, vertical: 0)
                }
                .chartXAxisLabels(labels)
                .chartAxisColor(Color(DialPalette.labelDim))
                .chartAxisFont(.caption2)
                .frame(height: 168)
                .padding(8)
                .overlay(Rectangle().stroke(DialPalette.dialGrey, lineWidth: DialMetrics.hairline))
            }
        }
    }

    private var delayLegend: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("How arcs work")
                .font(DialType.title(15))
                .foregroundStyle(DialPalette.railwayBlack)
            Text("A link appears when a signal follows an intake within six hours. Arc radius and opacity rise with strength; the red tick marks the midpoint delay.")
                .font(DialType.label(13))
                .foregroundStyle(DialPalette.labelDim)
        }
    }

    private func dayLabel(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }

    private func triggersSection(_ snapshot: TrendSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Rectangle()
                    .fill(DialPalette.symptomBrick)
                    .frame(width: 3, height: 14)
                Text("Likely triggers")
                    .font(DialType.title(17))
                    .foregroundStyle(DialPalette.railwayBlack)
                Spacer()
                if coordinator != nil {
                    Button("See all") {
                        coordinator?.openTriggerLibrary()
                    }
                    .font(DialType.caption())
                    .foregroundStyle(DialPalette.railwayRed)
                }
            }
            if snapshot.likelyTriggers.isEmpty {
                Text("Not enough repeated patterns yet.")
                    .font(DialType.label())
                    .foregroundStyle(DialPalette.labelDim)
            } else {
                ForEach(snapshot.likelyTriggers, id: \.self) { trigger in
                    Button {
                        coordinator?.openTriggerDetail(trigger)
                    } label: {
                        HStack(spacing: 10) {
                            DialIsotype(kind: trigger.intakeKind, size: 18)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(trigger.intakeKind.label) → \(trigger.signalKind.label)")
                                    .font(DialType.label(14))
                                    .foregroundStyle(DialPalette.railwayBlack)
                                Text(String(format: "avg %.0f min delay", trigger.averageDelayMinutes))
                                    .font(DialType.time(11))
                                    .foregroundStyle(DialPalette.labelDim)
                            }
                            Spacer()
                            Text("×\(trigger.occurrenceCount)")
                                .font(DialType.time(13))
                                .foregroundStyle(DialPalette.railwayBlack)
                        }
                        .padding(.vertical, 8)
                    }
                    .buttonStyle(.plain)
                    .overlay(alignment: .bottom) {
                        Rectangle()
                            .fill(DialPalette.dialGrey)
                            .frame(height: DialMetrics.hairline)
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        TrendsView(
            viewModel: DialContainer.preview().makeTrendsViewModel(),
            coordinator: DialCoordinator()
        )
    }
}
