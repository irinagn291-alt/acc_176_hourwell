import SwiftUI

struct RetentionPolicyView: View {
    @Bindable var viewModel: RetentionPolicyViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DialMetrics.sectionSpacing) {
                Text("Choose how long diary marks stay on device. Applying a shorter window prunes older entries immediately.")
                    .font(DialType.label(14))
                    .foregroundStyle(DialPalette.labelDim)

                Text("KEEP FOR")
                    .font(DialType.caption(10))
                    .tracking(1.2)
                    .foregroundStyle(DialPalette.labelDim)

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 72))], spacing: 8) {
                    ForEach(RetentionPolicy.presets, id: \.self) { days in
                        let selected = viewModel.preferences.retention.keepDays == days
                        Button {
                            Task { await viewModel.select(days: days) }
                        } label: {
                            VStack(spacing: 4) {
                                Text("\(days)")
                                    .font(DialType.time(18))
                                Text("days")
                                    .font(DialType.caption(10))
                            }
                            .foregroundStyle(selected ? DialPalette.dial : DialPalette.railwayBlack)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(selected ? DialPalette.railwayBlack : DialPalette.dial.opacity(0.7))
                            .overlay(
                                Rectangle()
                                    .stroke(DialPalette.railwayBlack, lineWidth: DialMetrics.hairline)
                            )
                        }
                        .buttonStyle(.plain)
                        .disabled(viewModel.isApplying)
                    }
                }

                Button {
                    Task { await viewModel.apply() }
                } label: {
                    Text(viewModel.isApplying ? "Applying…" : "Apply policy now")
                        .font(DialType.label(15, weight: .medium))
                        .foregroundStyle(DialPalette.railwayRed)
                }
                .disabled(viewModel.isApplying)

                if let status = viewModel.statusMessage {
                    Text(status)
                        .font(DialType.caption())
                        .foregroundStyle(DialPalette.labelDim)
                }

                Text(DialDisclaimer.text)
                    .font(DialType.caption())
                    .foregroundStyle(DialPalette.labelFaint)
            }
            .padding(DialMetrics.contentPadding)
        }
        .dialGround()
        .navigationTitle("Retention")
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.load() }
    }
}
