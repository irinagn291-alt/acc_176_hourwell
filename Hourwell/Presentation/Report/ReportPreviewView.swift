import SwiftUI
import UIKit

struct ReportPreviewView: View {
    @Bindable var viewModel: ReportPreviewViewModel
    @State private var showShare = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DialMetrics.sectionSpacing) {
                Image("DialReportCover")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity)
                    .accessibilityLabel("Report cover")

                Text("Diary report")
                    .font(DialType.title(22))
                    .foregroundStyle(DialPalette.railwayBlack)

                Text("Generate a PDF of the selected day with intakes, signals, links, and trends.")
                    .font(DialType.label(14))
                    .foregroundStyle(DialPalette.labelDim)

                DatePicker("Report day", selection: $viewModel.day, displayedComponents: .date)
                    .font(DialType.label(14))

                Button {
                    Task { await viewModel.generate() }
                } label: {
                    Text(viewModel.isGenerating ? "Generating…" : "Generate PDF")
                        .font(DialType.label(15, weight: .medium))
                        .foregroundStyle(DialPalette.dial)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(DialPalette.railwayRed)
                }
                .buttonStyle(.plain)
                .disabled(viewModel.isGenerating)

                if viewModel.pdfData != nil {
                    Button {
                        showShare = true
                    } label: {
                        Text("Share PDF")
                            .font(DialType.label(15, weight: .medium))
                            .foregroundStyle(DialPalette.railwayBlack)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .overlay(
                                Rectangle()
                                    .stroke(DialPalette.railwayBlack, lineWidth: DialMetrics.hairline)
                            )
                    }
                    .buttonStyle(.plain)
                }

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
        .navigationTitle("Report")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showShare) {
            if let data = viewModel.pdfData {
                ShareSheet(items: [data])
            }
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
