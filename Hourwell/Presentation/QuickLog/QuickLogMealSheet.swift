import SwiftUI

struct QuickLogMealSheet: View {
    @Bindable var viewModel: QuickLogMealViewModel
    let onDone: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DialMetrics.sectionSpacing) {
                    Image("DialMealIsotype")
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 140)
                        .frame(maxWidth: .infinity)
                        .accessibilityHidden(true)

                    Text("Kind")
                        .font(DialType.caption(10))
                        .tracking(1.2)
                        .foregroundStyle(DialPalette.labelDim)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 72))], spacing: 10) {
                        ForEach(viewModel.trackedKinds) { kind in
                            Button {
                                viewModel.kind = kind
                            } label: {
                                VStack(spacing: 6) {
                                    DialIsotype(kind: kind, size: 22)
                                    Text(kind.label)
                                        .font(DialType.caption())
                                        .foregroundStyle(
                                            viewModel.kind == kind
                                                ? DialPalette.dial
                                                : DialPalette.mealBlue
                                        )
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(
                                    viewModel.kind == kind
                                        ? DialPalette.mealBlue
                                        : DialPalette.dial.opacity(0.7)
                                )
                                .overlay(
                                    Rectangle()
                                        .stroke(DialPalette.mealBlue.opacity(0.5), lineWidth: DialMetrics.hairline)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Text("Portion")
                        .font(DialType.caption(10))
                        .tracking(1.2)
                        .foregroundStyle(DialPalette.labelDim)
                    HStack(spacing: 0) {
                        ForEach(IntakePortion.allCases) { portion in
                            Button {
                                viewModel.portion = portion
                            } label: {
                                Text(portion.label)
                                    .font(DialType.time(12))
                                    .foregroundStyle(
                                        viewModel.portion == portion
                                            ? DialPalette.dial
                                            : DialPalette.railwayBlack
                                    )
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(
                                        viewModel.portion == portion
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

                    DatePicker("Time", selection: $viewModel.recordedAt)
                        .font(DialType.label(14))
                        .foregroundStyle(DialPalette.railwayBlack)

                    TextField("Note (optional)", text: $viewModel.note, axis: .vertical)
                        .font(DialType.label(14))
                        .lineLimit(2...4)
                        .padding(10)
                        .overlay(Rectangle().stroke(DialPalette.dialGrey, lineWidth: DialMetrics.hairline))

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
            .navigationTitle("Quick log meal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: onDone)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task {
                            if await viewModel.save() { onDone() }
                        }
                    }
                    .disabled(viewModel.isSaving)
                }
            }
            .task { await viewModel.prepare() }
        }
    }
}
