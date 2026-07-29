import CoreData
import Foundation

/// Owns the persistent container and hands out scoped access to a private context.
public final class HourwellDataStore: @unchecked Sendable {
    public enum Location: Sendable {
        case onDisk
        case inMemory
    }

    nonisolated(unsafe) private static let sharedModel: NSManagedObjectModel =
        HourwellModelBuilder.makeModel()

    private let container: NSPersistentContainer
    private let context: NSManagedObjectContext

    public init(location: Location = .onDisk, name: String = "HourwellDiary") throws {
        container = NSPersistentContainer(name: name, managedObjectModel: Self.sharedModel)

        let description: NSPersistentStoreDescription
        switch location {
        case .inMemory:
            description = NSPersistentStoreDescription()
            description.type = NSInMemoryStoreType
        case .onDisk:
            description = container.persistentStoreDescriptions[0]
        }
        description.shouldAddStoreAsynchronously = false
        description.shouldMigrateStoreAutomatically = true
        description.shouldInferMappingModelAutomatically = true
        container.persistentStoreDescriptions = [description]

        var loadError: Error?
        container.loadPersistentStores { _, error in
            if let error { loadError = error }
        }
        if let loadError {
            if location == .onDisk,
               let url = container.persistentStoreDescriptions.first?.url {
                try? FileManager.default.removeItem(at: url)
                var retryError: Error?
                container.loadPersistentStores { _, error in
                    if let error { retryError = error }
                }
                if let retryError {
                    throw HourwellError.storeFailure(retryError.localizedDescription)
                }
            } else {
                throw HourwellError.storeFailure(loadError.localizedDescription)
            }
        }

        context = container.newBackgroundContext()
        context.mergePolicy = NSMergePolicy.mergeByPropertyObjectTrump
        context.automaticallyMergesChangesFromParent = true
    }

    public func perform<T: Sendable>(
        _ body: @escaping @Sendable (NSManagedObjectContext) throws -> T
    ) async throws -> T {
        let context = self.context
        return try await withCheckedThrowingContinuation { continuation in
            context.perform {
                do {
                    continuation.resume(returning: try body(context))
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
}
