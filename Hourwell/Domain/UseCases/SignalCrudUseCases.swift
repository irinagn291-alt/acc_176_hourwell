import Foundation

/// CRUD operations for signals.
public struct LoadSignalsUseCase: Sendable {
    private let repository: SignalRepository
    public init(repository: SignalRepository) { self.repository = repository }
    public func callAsFunction() async throws -> [Signal] { try await repository.fetchAll() }
}

public struct LoadSignalUseCase: Sendable {
    private let repository: SignalRepository
    public init(repository: SignalRepository) { self.repository = repository }
    public func callAsFunction(id: UUID) async throws -> Signal {
        guard let signal = try await repository.fetch(id: id) else {
            throw HourwellError.signalNotFound(id)
        }
        return signal
    }
}

public struct CreateSignalUseCase: Sendable {
    private let repository: SignalRepository
    public init(repository: SignalRepository) { self.repository = repository }
    public func callAsFunction(_ signal: Signal) async throws -> Signal {
        guard (1...5).contains(signal.severity) else { throw HourwellError.invalidSeverity }
        try await repository.save(signal)
        return signal
    }
}

public struct UpdateSignalUseCase: Sendable {
    private let repository: SignalRepository
    public init(repository: SignalRepository) { self.repository = repository }
    public func callAsFunction(_ signal: Signal) async throws -> Signal {
        guard (1...5).contains(signal.severity) else { throw HourwellError.invalidSeverity }
        guard try await repository.fetch(id: signal.id) != nil else {
            throw HourwellError.signalNotFound(signal.id)
        }
        try await repository.save(signal)
        return signal
    }
}

public struct DeleteSignalUseCase: Sendable {
    private let repository: SignalRepository
    public init(repository: SignalRepository) { self.repository = repository }
    public func callAsFunction(id: UUID) async throws {
        guard try await repository.fetch(id: id) != nil else {
            throw HourwellError.signalNotFound(id)
        }
        try await repository.delete(id: id)
    }
}
