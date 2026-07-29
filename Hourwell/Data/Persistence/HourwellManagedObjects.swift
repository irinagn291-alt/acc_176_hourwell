import CoreData
import Foundation

enum HourwellEntityName {
    static let intake = "IntakeEntity"
    static let signal = "SignalEntity"
}

@objc(IntakeEntity)
final class IntakeEntity: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var kindRaw: String
    @NSManaged var portionRaw: Int16
    @NSManaged var note: String
    @NSManaged var recordedAt: Date
}

@objc(SignalEntity)
final class SignalEntity: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var kindRaw: String
    @NSManaged var severity: Int16
    @NSManaged var note: String
    @NSManaged var recordedAt: Date
}
