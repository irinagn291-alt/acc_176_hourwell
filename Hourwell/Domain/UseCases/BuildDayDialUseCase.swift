import Foundation

/// Assembles a day dial from stored entries and computed links.
public struct BuildDayDialUseCase: Sendable {
    private let intakeRepository: IntakeRepository
    private let signalRepository: SignalRepository
    private let computeLinks: ComputeArcLinksUseCase

    public init(
        intakeRepository: IntakeRepository,
        signalRepository: SignalRepository,
        computeLinks: ComputeArcLinksUseCase = ComputeArcLinksUseCase()
    ) {
        self.intakeRepository = intakeRepository
        self.signalRepository = signalRepository
        self.computeLinks = computeLinks
    }

    /// Builds the dial for a calendar day.
    public func callAsFunction(day: Date, calendar: Calendar = .current) async throws -> DayDial {
        let intakes = try await intakeRepository.fetch(on: day, calendar: calendar)
        let signals = try await signalRepository.fetch(on: day, calendar: calendar)
        let links = computeLinks(intakes: intakes, signals: signals)
        return DayDial(day: calendar.startOfDay(for: day), intakes: intakes, signals: signals, links: links)
    }
}
