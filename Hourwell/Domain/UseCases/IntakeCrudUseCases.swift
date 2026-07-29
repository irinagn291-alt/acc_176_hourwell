import Foundation

/// CRUD operations for intakes.
public struct LoadIntakesUseCase: Sendable {
    private let repository: IntakeRepository
    public init(repository: IntakeRepository) { self.repository = repository }
    public func callAsFunction() async throws -> [Intake] { try await repository.fetchAll() }
}

public struct LoadIntakeUseCase: Sendable {
    private let repository: IntakeRepository
    public init(repository: IntakeRepository) { self.repository = repository }
    public func callAsFunction(id: UUID) async throws -> Intake {
        guard let intake = try await repository.fetch(id: id) else {
            throw HourwellError.intakeNotFound(id)
        }
        return intake
    }
}

public struct CreateIntakeUseCase: Sendable {
    private let repository: IntakeRepository
    public init(repository: IntakeRepository) { self.repository = repository }
    public func callAsFunction(_ intake: Intake) async throws -> Intake {
        try await repository.save(intake)
        return intake
    }
}

public struct UpdateIntakeUseCase: Sendable {
    private let repository: IntakeRepository
    public init(repository: IntakeRepository) { self.repository = repository }
    public func callAsFunction(_ intake: Intake) async throws -> Intake {
        guard try await repository.fetch(id: intake.id) != nil else {
            throw HourwellError.intakeNotFound(intake.id)
        }
        try await repository.save(intake)
        return intake
    }
}

public struct DeleteIntakeUseCase: Sendable {
    private let repository: IntakeRepository
    public init(repository: IntakeRepository) { self.repository = repository }
    public func callAsFunction(id: UUID) async throws {
        guard try await repository.fetch(id: id) != nil else {
            throw HourwellError.intakeNotFound(id)
        }
        try await repository.delete(id: id)
    }
}
