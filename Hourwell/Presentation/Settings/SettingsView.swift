import SwiftUI

struct SettingsView: View {
    @Bindable var viewModel: SettingsViewModel
    let coordinator: DialCoordinator
    @State private var showResetConfirm = false
    @State private var showShare = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DialMetrics.sectionSpacing) {
                panel(title: "Disclaimer") {
                    Text(DialDisclaimer.text)
                        .font(DialType.caption())
                        .foregroundStyle(DialPalette.labelDim)
                        .fixedSize(horizontal: false, vertical: true)
                }

                panel(title: "Reminders") {
                    Button {
                        coordinator.openFollowUpReminder()
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Follow-up after intake")
                                    .font(DialType.label(15))
                                    .foregroundStyle(DialPalette.railwayBlack)
                                Text(viewModel.preferences.followUpReminderEnabled ? "On" : "Off")
                                    .font(DialType.caption())
                                    .foregroundStyle(DialPalette.labelDim)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(DialPalette.labelFaint)
                        }
                    }
                    .buttonStyle(.plain)
                }

                panel(title: "Retention") {
                    Button {
                        coordinator.openRetentionPolicy()
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Keep diary entries")
                                    .font(DialType.label(15))
                                    .foregroundStyle(DialPalette.railwayBlack)
                                Text("\(viewModel.preferences.retention.keepDays) days")
                                    .font(DialType.caption())
                                    .foregroundStyle(DialPalette.labelDim)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(DialPalette.labelFaint)
                        }
                    }
                    .buttonStyle(.plain)
                }

                panel(title: "Explore") {
                    navRow("Compare days") { coordinator.openDayCompare() }
                    navRow("Trigger library") { coordinator.openTriggerLibrary() }
                    navRow("Report preview") { coordinator.openReportPreview() }
                }

                panel(title: "Export") {
                    Button {
                        Task {
                            await viewModel.exportReport()
                            showShare = viewModel.exportData != nil
                        }
                    } label: {
                        HStack {
                            Text(viewModel.isExporting ? "Preparing…" : "Export PDF report")
                                .font(DialType.label(15, weight: .medium))
                                .foregroundStyle(DialPalette.railwayRed)
                            Spacer()
                            Text("PDF")
                                .font(DialType.time(12))
                                .foregroundStyle(DialPalette.labelDim)
                        }
                    }
                    .disabled(viewModel.isExporting)
                    Text("Includes today's dial, trends, and the medical disclaimer.")
                        .font(DialType.caption())
                        .foregroundStyle(DialPalette.labelFaint)
                }

                panel(title: "Support") {
                    Link(destination: URL(string: "https://new-symtrace.pro/contact-us")!) {
                        HStack {
                            Text("Contact Us")
                                .font(DialType.label(15))
                                .foregroundStyle(DialPalette.railwayBlack)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(DialPalette.labelFaint)
                        }
                    }
                }

                panel(title: "Data") {
                    Button(role: .destructive) {
                        showResetConfirm = true
                    } label: {
                        Text("Reset all data")
                            .font(DialType.label(15))
                            .foregroundStyle(DialPalette.railwayRed)
                    }
                }

                panel(title: "Debug") {
                    Button {
                        coordinator.openPalette()
                    } label: {
                        Text("Design palette")
                            .font(DialType.label(15))
                            .foregroundStyle(DialPalette.railwayBlack)
                    }
                }

                if let message = viewModel.statusMessage {
                    Text(message)
                        .font(DialType.caption())
                        .foregroundStyle(DialPalette.labelDim)
                }
            }
            .padding(DialMetrics.contentPadding)
        }
        .dialGround()
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.load() }
        .confirmationDialog("Reset all diary data?", isPresented: $showResetConfirm, titleVisibility: .visible) {
            Button("Reset", role: .destructive) {
                Task { await viewModel.resetAll() }
            }
            Button("Cancel", role: .cancel) {}
        }
        .sheet(isPresented: $showShare) {
            if let data = viewModel.exportData {
                ShareSheet(items: [data])
            }
        }
    }

    private func navRow(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(DialType.label(15))
                    .foregroundStyle(DialPalette.railwayBlack)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(DialPalette.labelFaint)
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(.plain)
    }

    private func panel<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title.uppercased())
                .font(DialType.caption(10))
                .tracking(1.2)
                .foregroundStyle(DialPalette.labelDim)
            content()
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(Rectangle().stroke(DialPalette.dialGrey, lineWidth: DialMetrics.hairline))
    }
}

#Preview {
    NavigationStack {
        SettingsView(
            viewModel: DialContainer.preview().makeSettingsViewModel(),
            coordinator: DialCoordinator()
        )
    }
}
