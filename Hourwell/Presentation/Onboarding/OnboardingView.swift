import SwiftUI

struct OnboardingView: View {
    @Bindable var viewModel: OnboardingViewModel
    let onComplete: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            liveDialPreview
                .padding(.top, 12)

            stepRail
                .padding(.horizontal, DialMetrics.contentPadding)
                .padding(.top, 12)

            stepContent
                .padding(DialMetrics.contentPadding)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .background(DialPalette.dial)

            HStack {
                if viewModel.step > 0 {
                    Button("Back") { viewModel.step -= 1 }
                        .font(DialType.label())
                        .foregroundStyle(DialPalette.labelDim)
                }
                Spacer()
                Button(viewModel.step == 4 ? "Start" : "Next") {
                    if viewModel.step == 4 {
                        Task {
                            await viewModel.complete()
                            onComplete()
                        }
                    } else {
                        viewModel.advance()
                    }
                }
                .font(DialType.label(16, weight: .medium))
                .foregroundStyle(DialPalette.railwayRed)
            }
            .padding(DialMetrics.contentPadding)
            .background(DialPalette.dial)
        }
        // Flat paper — DialPaper watermark fights onboarding copy.
        .background(DialPalette.dial.ignoresSafeArea())
    }

    private var liveDialPreview: some View {
        VStack(spacing: 8) {
            DialClockView(
                dial: viewModel.previewDial,
                showHands: true,
                animateArcs: true,
                interactive: false
            )
            .frame(height: 240)
            .animation(DialMotion.arcDraw(reduceMotion: false), value: viewModel.previewDial)

            Text(previewCaption)
                .font(DialType.time(11))
                .foregroundStyle(DialPalette.railwayBlack.opacity(0.72))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(DialPalette.dial)
                .overlay {
                    Rectangle()
                        .stroke(DialPalette.dialGrey, lineWidth: DialMetrics.hairline)
                }
        }
        .frame(maxWidth: .infinity)
        .background(DialPalette.dial)
    }

    private var previewCaption: String {
        let dial = viewModel.previewDial
        return "LIVE  ·  \(dial.intakes.count) meals  ·  \(dial.signals.count) signals  ·  \(dial.links.count) arcs"
    }

    private var stepRail: some View {
        HStack(spacing: 6) {
            ForEach(0..<5, id: \.self) { index in
                Rectangle()
                    .fill(index <= viewModel.step ? DialPalette.railwayRed : DialPalette.dialGrey)
                    .frame(height: 2)
            }
        }
    }

    @ViewBuilder
    private var stepContent: some View {
        switch viewModel.step {
        case 0:
            stepIntro
        case 1:
            intakePicker
        case 2:
            signalPicker
        case 3:
            reminderStep
        default:
            readyStep
        }
    }

    private var stepIntro: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Track your day on a clock")
                .font(DialType.title(22))
                .foregroundStyle(DialPalette.railwayBlack)
            Text("Hourwell maps meals and symptoms on a 24-hour dial. Links appear when a signal follows food within six hours. The preview above fills as you choose.")
                .font(DialType.label())
                .foregroundStyle(DialPalette.railwayBlack.opacity(0.72))
            Text(DialDisclaimer.text)
                .font(DialType.caption())
                .foregroundStyle(DialPalette.railwayBlack.opacity(0.55))
        }
    }

    private var intakePicker: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("What do you eat?")
                .font(DialType.title())
                .foregroundStyle(DialPalette.railwayBlack)
            Text("Selected kinds appear as Isotype marks on the LIVE dial.")
                .font(DialType.caption())
                .foregroundStyle(DialPalette.labelDim)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))], spacing: 8) {
                ForEach(IntakeKind.allCases) { kind in
                    toggleChip(
                        label: kind.label,
                        isOn: viewModel.trackedIntakes.contains(kind),
                        leading: { DialIsotype(kind: kind, size: 16) }
                    ) {
                        viewModel.toggleIntake(kind)
                    }
                }
            }
        }
    }

    private var signalPicker: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("What do you feel?")
                .font(DialType.title())
                .foregroundStyle(DialPalette.railwayBlack)
            Text("Signals become brick diamonds; arcs form when they follow meals.")
                .font(DialType.caption())
                .foregroundStyle(DialPalette.labelDim)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 88))], spacing: 8) {
                ForEach(SignalKind.allCases) { kind in
                    toggleChip(label: kind.label, isOn: viewModel.trackedSignals.contains(kind)) {
                        viewModel.toggleSignal(kind)
                    }
                }
            }
        }
    }

    private var reminderStep: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Follow-up reminders?")
                .font(DialType.title())
                .foregroundStyle(DialPalette.railwayBlack)
            Toggle("Remind me to check in after meals", isOn: $viewModel.followUpEnabled)
                .font(DialType.label())
                .tint(DialPalette.railwayRed)
            Text("Reminders are local only. Hourwell does not use HealthKit.")
                .font(DialType.caption())
                .foregroundStyle(DialPalette.railwayBlack.opacity(0.55))
        }
    }

    private var readyStep: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Your dial is ready")
                .font(DialType.title(22))
                .foregroundStyle(DialPalette.railwayBlack)
            Text("The LIVE preview shows how your choices will look. Tap Start to open Today.")
                .font(DialType.label())
                .foregroundStyle(DialPalette.labelDim)
        }
    }

    private func toggleChip(
        label: String,
        isOn: Bool,
        action: @escaping () -> Void
    ) -> some View {
        toggleChip(label: label, isOn: isOn, leading: { EmptyView() }, action: action)
    }

    private func toggleChip<Leading: View>(
        label: String,
        isOn: Bool,
        @ViewBuilder leading: () -> Leading,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                leading()
                Text(label)
                    .font(DialType.label(13))
                    .foregroundStyle(isOn ? DialPalette.dial : DialPalette.railwayBlack)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity)
            .background(isOn ? DialPalette.mealBlue : DialPalette.dial)
            .overlay(
                Rectangle()
                    .stroke(isOn ? DialPalette.mealBlue : DialPalette.dialGrey, lineWidth: DialMetrics.hairline)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    OnboardingView(viewModel: DialContainer.preview().makeOnboardingViewModel()) {}
}
