import Foundation
import UIKit

/// Renders a diary report as a PDF with selectable text.
public struct HourwellPDFRenderer: DiaryReportRendering {
    private static let pageSize = CGSize(width: 595, height: 842)
    private static let margin: CGFloat = 56

    public init() {}

    public func renderPDF(_ report: DiaryReport) throws -> Data {
        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(origin: .zero, size: Self.pageSize))
        let formatter = DateFormatter()
        formatter.dateStyle = .long

        return renderer.pdfData { context in
            context.beginPage()
            var y = Self.margin
            y = self.draw(Self.styled("Hourwell Diary Report", size: 22, weight: .medium), at: y)
            y = self.draw(Self.styled(formatter.string(from: report.day), size: 13), at: y, spacing: 24)

            y = self.draw(Self.styled("INTAKES", size: 10, tracking: 1.4), at: y)
            if report.dial.intakes.isEmpty {
                y = self.draw(Self.styled("No intakes logged.", size: 12), at: y, spacing: 16)
            } else {
                for intake in report.dial.intakes {
                    let time = Self.timeString(intake.recordedAt)
                    y = self.draw(Self.styled("\(time) — \(intake.kind.label)", size: 12, weight: .medium), at: y, spacing: 4)
                    if !intake.note.isEmpty {
                        y = self.draw(Self.styled(intake.note, size: 11), at: y, spacing: 8)
                    }
                }
                y += 8
            }

            y = self.draw(Self.styled("SIGNALS", size: 10, tracking: 1.4), at: y)
            if report.dial.signals.isEmpty {
                y = self.draw(Self.styled("No signals logged.", size: 12), at: y, spacing: 16)
            } else {
                for signal in report.dial.signals {
                    let time = Self.timeString(signal.recordedAt)
                    y = self.draw(
                        Self.styled("\(time) — \(signal.kind.label) (severity \(signal.severity))", size: 12, weight: .medium),
                        at: y,
                        spacing: 4
                    )
                    if !signal.note.isEmpty {
                        y = self.draw(Self.styled(signal.note, size: 11), at: y, spacing: 8)
                    }
                }
                y += 8
            }

            y = self.draw(Self.styled("LINKS", size: 10, tracking: 1.4), at: y)
            y = self.draw(
                Self.styled("\(report.dial.links.count) correlation(s) within 6 hours.", size: 12),
                at: y,
                spacing: 16
            )

            y = self.draw(
                Self.styled(
                    String(format: "Average delay: %.0f min over 7 days.", report.trends.averageDelayMinutes),
                    size: 12
                ),
                at: y,
                spacing: 24
            )

            _ = self.draw(Self.styled(report.disclaimer, size: 9), at: y, spacing: 0)
        }
    }

    private func draw(_ string: NSAttributedString, at y: CGFloat, spacing: CGFloat = 12) -> CGFloat {
        let width = Self.pageSize.width - Self.margin * 2
        let height = string.boundingRect(
            with: CGSize(width: width, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            context: nil
        ).height
        string.draw(
            with: CGRect(x: Self.margin, y: y, width: width, height: height),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            context: nil
        )
        return y + height + spacing
    }

    private static func timeString(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f.string(from: date)
    }

    private static func styled(
        _ text: String,
        size: CGFloat,
        weight: UIFont.Weight = .regular,
        tracking: CGFloat = 0
    ) -> NSAttributedString {
        let font = UIFont.systemFont(ofSize: size, weight: weight)
        var attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: UIColor.black]
        if tracking > 0 {
            attrs[.kern] = tracking
        }
        return NSAttributedString(string: text, attributes: attrs)
    }
}
