import CoreData
import Foundation

enum IntakeMapping {
    static func intake(from entity: IntakeEntity) -> Intake {
        Intake(
            id: entity.id,
            kind: IntakeKind(rawValue: entity.kindRaw) ?? .snack,
            portion: IntakePortion(rawValue: Int(entity.portionRaw)) ?? .medium,
            note: entity.note,
            recordedAt: entity.recordedAt
        )
    }

    static func apply(_ intake: Intake, to entity: IntakeEntity) {
        entity.id = intake.id
        entity.kindRaw = intake.kind.rawValue
        entity.portionRaw = Int16(intake.portion.rawValue)
        entity.note = intake.note
        entity.recordedAt = intake.recordedAt
    }
}

enum SignalMapping {
    static func signal(from entity: SignalEntity) -> Signal {
        Signal(
            id: entity.id,
            kind: SignalKind(rawValue: entity.kindRaw) ?? .other,
            severity: Int(entity.severity),
            note: entity.note,
            recordedAt: entity.recordedAt
        )
    }

    static func apply(_ signal: Signal, to entity: SignalEntity) {
        entity.id = signal.id
        entity.kindRaw = signal.kind.rawValue
        entity.severity = Int16(signal.severity)
        entity.note = signal.note
        entity.recordedAt = signal.recordedAt
    }
}

enum DayRange {
    static func bounds(for day: Date, calendar: Calendar) -> (start: Date, end: Date) {
        let start = calendar.startOfDay(for: day)
        let end = calendar.date(byAdding: .day, value: 1, to: start) ?? start.addingTimeInterval(86_400)
        return (start, end)
    }
}
