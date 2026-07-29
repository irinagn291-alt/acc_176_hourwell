import Foundation

/// Maximum hours after an intake within which a signal may be linked.
public enum CorrelationWindow {
  public static let maxHours: Double = 6
  public static let maxMinutes: Int = Int(maxHours * 60)
}

/// Computes arc links between intakes and signals within the correlation window.
public struct ComputeArcLinksUseCase: Sendable {
    public init() {}

    /// Finds every signal that follows an intake within 0–6 hours.
    public func callAsFunction(
        intakes: [Intake],
        signals: [Signal],
        maxDelayMinutes: Int = CorrelationWindow.maxMinutes
    ) -> [ArcLink] {
        var links: [ArcLink] = []
        let sortedIntakes = intakes.sorted { $0.recordedAt < $1.recordedAt }
        let sortedSignals = signals.sorted { $0.recordedAt < $1.recordedAt }

        for intake in sortedIntakes {
            for signal in sortedSignals {
                let delay = signal.recordedAt.timeIntervalSince(intake.recordedAt)
                guard delay >= 0 else { continue }
                let minutes = Int(delay / 60)
                guard minutes <= maxDelayMinutes else { continue }
                let delayFactor = 1 - Double(minutes) / Double(maxDelayMinutes)
                let severityFactor = Double(signal.severity) / 5
                let strength = (delayFactor * 0.6 + severityFactor * 0.4).clamped(to: 0...1)
                links.append(
                    ArcLink(
                        intakeID: intake.id,
                        signalID: signal.id,
                        delayMinutes: minutes,
                        strength: strength
                    )
                )
            }
        }
        return links
    }
}

private extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
