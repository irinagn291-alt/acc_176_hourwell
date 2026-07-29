import SwiftUI

struct DayCompareView: View {
    @Bindable var viewModel: DayCompareViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DialMetrics.sectionSpacing) {
                Image("DialCompareBanner")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity)
                    .accessibilityHidden(true)

                HStack(spacing: 16) {
                    dateColumn(title: "Day A", selection: $viewModel.leftDay)
                    dateColumn(title: "Day B", selection: $viewModel.rightDay)
                }

                if viewModel.isLoading {
                    ProgressView().frame(maxWidth: .infinity, minHeight: 160)
                } else if let comparison = viewModel.comparison {
                    HStack(spacing: 12) {
                        miniDial(comparison.left, title: "A")
                        miniDial(comparison.right, title: "B")
                    }

                    differingSection(comparison.differingMarks)
                }

                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(DialType.caption())
                        .foregroundStyle(DialPalette.railwayRed)
                }

                Text(DialDisclaimer.text)
                    .font(DialType.caption())
                    .foregroundStyle(DialPalette.labelFaint)
            }
            .padding(DialMetrics.contentPadding)
        }
        .dialGround()
        .navigationTitle("Compare days")
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.load() }
        .onChange(of: viewModel.leftDay) { _, _ in Task { await viewModel.load() } }
        .onChange(of: viewModel.rightDay) { _, _ in Task { await viewModel.load() } }
    }

    private func dateColumn(title: String, selection: Binding<Date>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title.uppercased())
                .font(DialType.caption(10))
                .tracking(1.2)
                .foregroundStyle(DialPalette.labelDim)
            DatePicker("", selection: selection, displayedComponents: .date)
                .labelsHidden()
                .font(DialType.time(13))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func miniDial(_ dial: DayDial, title: String) -> some View {
        VStack(spacing: 8) {
            Text(title)
                .font(DialType.caption())
                .foregroundStyle(DialPalette.labelDim)
            DialClockView(dial: dial, showHands: false, animateArcs: false, interactive: false)
                .frame(maxWidth: 180)
            Text("\(dial.intakes.count) meals · \(dial.signals.count) signals")
                .font(DialType.time(10))
                .foregroundStyle(DialPalette.labelDim)
        }
        .frame(maxWidth: .infinity)
    }

    private func differingSection(_ marks: [DifferingMarkSummary]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Rectangle()
                    .fill(DialPalette.railwayRed)
                    .frame(width: 3, height: 14)
                Text("Differing marks")
                    .font(DialType.title(17))
                    .foregroundStyle(DialPalette.railwayBlack)
            }
            if marks.isEmpty {
                Text("No count differences for these two days.")
                    .font(DialType.label())
                    .foregroundStyle(DialPalette.labelDim)
            } else {
                ForEach(marks) { mark in
                    HStack {
                        Text(mark.label)
                            .font(DialType.label(14))
                            .foregroundStyle(
                                mark.category == .intake
                                    ? DialPalette.mealBlue
                                    : DialPalette.symptomBrick
                            )
                        Spacer()
                        Text("A \(mark.leftCount) · B \(mark.rightCount)")
                            .font(DialType.time(12))
                            .foregroundStyle(DialPalette.railwayBlack)
                    }
                    .padding(.vertical, 6)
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
