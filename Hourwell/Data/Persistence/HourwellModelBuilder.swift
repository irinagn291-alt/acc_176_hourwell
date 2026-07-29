import CoreData
import Foundation

/// Assembles the Core Data model in code.
public enum HourwellModelBuilder {
    public static func makeModel() -> NSManagedObjectModel {
        let intake = NSEntityDescription()
        intake.name = HourwellEntityName.intake
        intake.managedObjectClassName = NSStringFromClass(IntakeEntity.self)
        let portion = attribute("portionRaw", .integer16AttributeType)
        portion.defaultValue = NSNumber(value: Int16(IntakePortion.medium.rawValue))
        intake.properties = [
            attribute("id", .UUIDAttributeType),
            attribute("kindRaw", .stringAttributeType),
            portion,
            attribute("note", .stringAttributeType),
            attribute("recordedAt", .dateAttributeType)
        ]
        intake.uniquenessConstraints = [["id"]]

        let signal = NSEntityDescription()
        signal.name = HourwellEntityName.signal
        signal.managedObjectClassName = NSStringFromClass(SignalEntity.self)
        signal.properties = [
            attribute("id", .UUIDAttributeType),
            attribute("kindRaw", .stringAttributeType),
            attribute("severity", .integer16AttributeType),
            attribute("note", .stringAttributeType),
            attribute("recordedAt", .dateAttributeType)
        ]
        signal.uniquenessConstraints = [["id"]]

        let model = NSManagedObjectModel()
        model.entities = [intake, signal]
        return model
    }

    private static func attribute(
        _ name: String,
        _ type: NSAttributeType,
        optional: Bool = false
    ) -> NSAttributeDescription {
        let description = NSAttributeDescription()
        description.name = name
        description.attributeType = type
        description.isOptional = optional
        return description
    }
}
