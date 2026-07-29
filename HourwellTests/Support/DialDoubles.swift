import Foundation
@testable import Hourwell

final class RecordingIntakeRepository: IntakeRepository, @unchecked Sendable {
    enum Call: Equatable {
        case fetchAll, fetch(UUID), save(UUID), delete(UUID), deleteBefore
    }

    private let lock = NSLock()
    private var storage: [UUID: Intake] = [:]
    private var recorded: [Call] = []
    private var failure: HourwellError?

    init(_ intakes: [Intake] = []) {
        storage = Dictionary(uniqueKeysWithValues: intakes.map { ($0.id, $0) })
    }

    var calls: [Call] { lock.withLock { recorded } }
    var stored: [Intake] { lock.withLock { Array(storage.values) } }

    func failEverything(with error: HourwellError) {
        lock.withLock { failure = error }
    }

    private func check() throws {
        if let failure = lock.withLock({ failure }) { throw failure }
    }

    func fetchAll() async throws -> [Intake] {
        lock.withLock { recorded.append(.fetchAll) }
        try check()
        return lock.withLock { storage.values.sorted { $0.recordedAt > $1.recordedAt } }
    }

    func fetch(id: UUID) async throws -> Intake? {
        lock.withLock { recorded.append(.fetch(id)) }
        try check()
        return lock.withLock { storage[id] }
    }

    func fetch(on day: Date, calendar: Calendar) async throws -> [Intake] {
        let range = DayRange.bounds(for: day, calendar: calendar)
        return try await fetch(from: range.start, to: range.end)
    }

    func fetch(from start: Date, to end: Date) async throws -> [Intake] {
        try check()
        return lock.withLock {
            storage.values.filter { $0.recordedAt >= start && $0.recordedAt < end }
                .sorted { $0.recordedAt < $1.recordedAt }
        }
    }

    func save(_ intake: Intake) async throws {
        lock.withLock { recorded.append(.save(intake.id)) }
        try check()
        lock.withLock { storage[intake.id] = intake }
    }

    func delete(id: UUID) async throws {
        lock.withLock { recorded.append(.delete(id)) }
        try check()
        lock.withLock { storage[id] = nil }
    }

    func deleteBefore(_ date: Date) async throws -> Int {
        lock.withLock { recorded.append(.deleteBefore) }
        try check()
        return lock.withLock {
            let removed = storage.values.filter { $0.recordedAt < date }
            removed.forEach { storage[$0.id] = nil }
            return removed.count
        }
    }
}

final class RecordingSignalRepository: SignalRepository, @unchecked Sendable {
    enum Call: Equatable {
        case fetchAll, fetch(UUID), save(UUID), delete(UUID), deleteBefore
    }

    private let lock = NSLock()
    private var storage: [UUID: Signal] = [:]
    private var recorded: [Call] = []
    private var failure: HourwellError?

    init(_ signals: [Signal] = []) {
        storage = Dictionary(uniqueKeysWithValues: signals.map { ($0.id, $0) })
    }

    var calls: [Call] { lock.withLock { recorded } }
    var stored: [Signal] { lock.withLock { Array(storage.values) } }

    func failEverything(with error: HourwellError) {
        lock.withLock { failure = error }
    }

    private func check() throws {
        if let failure = lock.withLock({ failure }) { throw failure }
    }

    func fetchAll() async throws -> [Signal] {
        lock.withLock { recorded.append(.fetchAll) }
        try check()
        return lock.withLock { storage.values.sorted { $0.recordedAt > $1.recordedAt } }
    }

    func fetch(id: UUID) async throws -> Signal? {
        lock.withLock { recorded.append(.fetch(id)) }
        try check()
        return lock.withLock { storage[id] }
    }

    func fetch(on day: Date, calendar: Calendar) async throws -> [Signal] {
        let range = DayRange.bounds(for: day, calendar: calendar)
        return try await fetch(from: range.start, to: range.end)
    }

    func fetch(from start: Date, to end: Date) async throws -> [Signal] {
        try check()
        return lock.withLock {
            storage.values.filter { $0.recordedAt >= start && $0.recordedAt < end }
                .sorted { $0.recordedAt < $1.recordedAt }
        }
    }

    func save(_ signal: Signal) async throws {
        lock.withLock { recorded.append(.save(signal.id)) }
        try check()
        lock.withLock { storage[signal.id] = signal }
    }

    func delete(id: UUID) async throws {
        lock.withLock { recorded.append(.delete(id)) }
        try check()
        lock.withLock { storage[id] = nil }
    }

    func deleteBefore(_ date: Date) async throws -> Int {
        lock.withLock { recorded.append(.deleteBefore) }
        try check()
        return lock.withLock {
            let removed = storage.values.filter { $0.recordedAt < date }
            removed.forEach { storage[$0.id] = nil }
            return removed.count
        }
    }
}

final class MemorySettingsStore: SettingsStore, @unchecked Sendable {
    private let lock = NSLock()
    private var preferences: DialPreferences

    init(_ preferences: DialPreferences = .fresh) {
        self.preferences = preferences
    }

    func load() async -> DialPreferences {
        lock.withLock { preferences }
    }

    func save(_ preferences: DialPreferences) async {
        lock.withLock { self.preferences = preferences }
    }
}

final class SpyReportRenderer: DiaryReportRendering, @unchecked Sendable {
    private let lock = NSLock()
    private var received: DiaryReport?

    var lastReport: DiaryReport? { lock.withLock { received } }

    func renderPDF(_ report: DiaryReport) throws -> Data {
        lock.withLock { received = report }
        return Data("pdf".utf8)
    }
}

final class SpyNotificationScheduler: NotificationScheduling, @unchecked Sendable {
    private let lock = NSLock()
    private(set) var authorized = false
    private(set) var scheduledCount = 0
    private(set) var cancelled = false

    func requestAuthorization() async -> Bool {
        lock.withLock { authorized = true }
        return true
    }

    func scheduleFollowUp(after intake: Intake, delayHours: Int) async {
        lock.withLock { scheduledCount += 1 }
    }

    func cancelAll() async {
        lock.withLock { cancelled = true }
    }
}
