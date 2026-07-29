import CoreData
import Foundation

/// Core Data backed storage for intakes.
public final class CoreDataIntakeRepository: IntakeRepository {
    private let store: HourwellDataStore

    public init(store: HourwellDataStore) {
        self.store = store
    }

    public func fetchAll() async throws -> [Intake] {
        try await store.perform { context in
            let request = NSFetchRequest<IntakeEntity>(entityName: HourwellEntityName.intake)
            request.sortDescriptors = [NSSortDescriptor(key: "recordedAt", ascending: false)]
            return try context.fetch(request).map(IntakeMapping.intake(from:))
        }
    }

    public func fetch(id: UUID) async throws -> Intake? {
        try await store.perform { context in
            try Self.row(id: id, in: context).map(IntakeMapping.intake(from:))
        }
    }

    public func fetch(on day: Date, calendar: Calendar) async throws -> [Intake] {
        let range = DayRange.bounds(for: day, calendar: calendar)
        return try await fetch(from: range.start, to: range.end)
    }

    public func fetch(from start: Date, to end: Date) async throws -> [Intake] {
        try await store.perform { context in
            let request = NSFetchRequest<IntakeEntity>(entityName: HourwellEntityName.intake)
            request.predicate = NSPredicate(format: "recordedAt >= %@ AND recordedAt < %@", start as NSDate, end as NSDate)
            request.sortDescriptors = [NSSortDescriptor(key: "recordedAt", ascending: true)]
            return try context.fetch(request).map(IntakeMapping.intake(from:))
        }
    }

    public func save(_ intake: Intake) async throws {
        try await store.perform { context in
            let entity = try Self.row(id: intake.id, in: context) ?? IntakeEntity(context: context)
            IntakeMapping.apply(intake, to: entity)
            try Self.commit(context)
        }
    }

    public func delete(id: UUID) async throws {
        try await store.perform { context in
            guard let entity = try Self.row(id: id, in: context) else { return }
            context.delete(entity)
            try Self.commit(context)
        }
    }

    public func deleteBefore(_ date: Date) async throws -> Int {
        try await store.perform { context in
            let request = NSFetchRequest<IntakeEntity>(entityName: HourwellEntityName.intake)
            request.predicate = NSPredicate(format: "recordedAt < %@", date as NSDate)
            let rows = try context.fetch(request)
            rows.forEach { context.delete($0) }
            try Self.commit(context)
            return rows.count
        }
    }

    private static func row(id: UUID, in context: NSManagedObjectContext) throws -> IntakeEntity? {
        let request = NSFetchRequest<IntakeEntity>(entityName: HourwellEntityName.intake)
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try context.fetch(request).first
    }

    private static func commit(_ context: NSManagedObjectContext) throws {
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            context.rollback()
            throw HourwellError.storeFailure(error.localizedDescription)
        }
    }
}
