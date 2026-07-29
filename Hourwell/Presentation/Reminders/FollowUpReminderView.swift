import SwiftUI

struct FollowUpReminderView: View {
    @Bindable var viewModel: FollowUpReminderViewModel

    private let delayOptions = [1, 2, 3, 4, 6]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DialMetrics.sectionSpacing) {
                Text("After you log an intake, Hourwell can fire a local reminder to check for signals.")
                    .font(DialType.label(14))
                    .foregroundStyle(DialPalette.labelDim)

                Toggle(isOn: enabledBinding) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Enable follow-up")
                            .font(DialType.label(15))
                            .foregroundStyle(DialPalette.railwayBlack)
                        Text("Uses local notifications only.")
                            .font(DialType.caption())
                            .foregroundStyle(DialPalette.labelDim)
                    }
                }
                .tint(DialPalette.railwayRed)

                Text("DELAY")
                    .font(DialType.caption(10))
                    .tracking(1.2)
                    .foregroundStyle(DialPalette.labelDim)

                HStack(spacing: 0) {
                    ForEach(delayOptions, id: \.self) { hours in
                        Button {
                            Task { await viewModel.setDelayHours(hours) }
                        } label: {
                            Text("\(hours)h")
                                .font(DialType.time(12))
                                .foregroundStyle(
                                    viewModel.preferences.followUpDelayHours == hours
                                        ? DialPalette.dial
                                        : DialPalette.railwayBlack
                                )
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(
                                    viewModel.preferences.followUpDelayHours == hours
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
                .disabled(!viewModel.preferences.followUpReminderEnabled)
                .opacity(viewModel.preferences.followUpReminderEnabled ? 1 : 0.45)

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
        .navigationTitle("Follow-up")
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.load() }
    }

    private var enabledBinding: Binding<Bool> {
        Binding(
            get: { viewModel.preferences.followUpReminderEnabled },
            set: { newValue in Task { await viewModel.setEnabled(newValue) } }
        )
    }
}
