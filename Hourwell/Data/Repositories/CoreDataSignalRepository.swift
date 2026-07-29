import CoreData
import Foundation

/// Core Data backed storage for signals.
public final class CoreDataSignalRepository: SignalRepository {
    private let store: HourwellDataStore

    public init(store: HourwellDataStore) {
        self.store = store
    }

    public func fetchAll() async throws -> [Signal] {
        try await store.perform { context in
            let request = NSFetchRequest<SignalEntity>(entityName: HourwellEntityName.signal)
            request.sortDescriptors = [NSSortDescriptor(key: "recordedAt", ascending: false)]
            return try context.fetch(request).map(SignalMapping.signal(from:))
        }
    }

    public func fetch(id: UUID) async throws -> Signal? {
        try await store.perform { context in
            try Self.row(id: id, in: context).map(SignalMapping.signal(from:))
        }
    }

    public func fetch(on day: Date, calendar: Calendar) async throws -> [Signal] {
        let range = DayRange.bounds(for: day, calendar: calendar)
        return try await fetch(from: range.start, to: range.end)
    }

    public func fetch(from start: Date, to end: Date) async throws -> [Signal] {
        try await store.perform { context in
            let request = NSFetchRequest<SignalEntity>(entityName: HourwellEntityName.signal)
            request.predicate = NSPredicate(format: "recordedAt >= %@ AND recordedAt < %@", start as NSDate, end as NSDate)
            request.sortDescriptors = [NSSortDescriptor(key: "recordedAt", ascending: true)]
            return try context.fetch(request).map(SignalMapping.signal(from:))
        }
    }

    public func save(_ signal: Signal) async throws {
        try await store.perform { context in
            let entity = try Self.row(id: signal.id, in: context) ?? SignalEntity(context: context)
            SignalMapping.apply(signal, to: entity)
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
            let request = NSFetchRequest<SignalEntity>(entityName: HourwellEntityName.signal)
            request.predicate = NSPredicate(format: "recordedAt < %@", date as NSDate)
            let rows = try context.fetch(request)
            rows.forEach { context.delete($0) }
            try Self.commit(context)
            return rows.count
        }
    }

    private static func row(id: UUID, in context: NSManagedObjectContext) throws -> SignalEntity? {
        let request = NSFetchRequest<SignalEntity>(entityName: HourwellEntityName.signal)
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
