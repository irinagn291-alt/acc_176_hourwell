import SwiftUI

struct QuickLogSignalSheet: View {
    @Bindable var viewModel: QuickLogSignalViewModel
    let onDone: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DialMetrics.sectionSpacing) {
                    Image("DialSignalIsotype")
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 140)
                        .frame(maxWidth: .infinity)
                        .accessibilityHidden(true)

                    Text("Kind")
                        .font(DialType.caption(10))
                        .tracking(1.2)
                        .foregroundStyle(DialPalette.labelDim)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 88))], spacing: 8) {
                        ForEach(viewModel.trackedKinds) { kind in
                            Button {
                                viewModel.kind = kind
                            } label: {
                                Text(kind.label)
                                    .font(DialType.label(13))
                                    .foregroundStyle(
                                        viewModel.kind == kind
                                            ? DialPalette.dial
                                            : DialPalette.symptomBrick
                                    )
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(
                                        viewModel.kind == kind
                                            ? DialPalette.symptomBrick
                                            : DialPalette.dial.opacity(0.7)
                                    )
                                    .overlay(
                                        Rectangle()
                                            .stroke(
                                                DialPalette.symptomBrick.opacity(0.5),
                                                lineWidth: DialMetrics.hairline
                                            )
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Text("Severity")
                        .font(DialType.caption(10))
                        .tracking(1.2)
                        .foregroundStyle(DialPalette.labelDim)
                    HStack(spacing: 0) {
                        ForEach(1...5, id: \.self) { level in
                            Button {
                                viewModel.severity = level
                            } label: {
                                Text("\(level)")
                                    .font(DialType.time(14))
                                    .foregroundStyle(
                                        viewModel.severity == level
                                            ? DialPalette.dial
                                            : DialPalette.railwayBlack
                                    )
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(
                                        viewModel.severity == level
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

                    DatePicker("Time", selection: $viewModel.recordedAt)
                        .font(DialType.label(14))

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
            .navigationTitle("Quick log signal")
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
