import Foundation

#if targetEnvironment(simulator)
/// Seeds sample diary data on first simulator launch.
struct SimulatorDialSeeder {
    private let intakeRepository: IntakeRepository
    private let signalRepository: SignalRepository

    init(intakeRepository: IntakeRepository, signalRepository: SignalRepository) {
        self.intakeRepository = intakeRepository
        self.signalRepository = signalRepository
    }

    func seedIfEmpty(calendar: Calendar = .current) async throws {
        let existing = try await intakeRepository.fetchAll()
        guard existing.isEmpty else { return }

        let today = calendar.startOfDay(for: Date())
        let breakfast = calendar.date(bySettingHour: 8, minute: 15, second: 0, of: today)!
        let lunch = calendar.date(bySettingHour: 12, minute: 45, second: 0, of: today)!
        let symptom = calendar.date(bySettingHour: 14, minute: 30, second: 0, of: today)!

        try await intakeRepository.save(Intake(kind: .breakfast, note: "Oats and coffee", recordedAt: breakfast))
        try await intakeRepository.save(Intake(kind: .lunch, note: "Sandwich", recordedAt: lunch))
        try await signalRepository.save(Signal(kind: .bloating, severity: 3, note: "After lunch", recordedAt: symptom))
    }
}
#endif
