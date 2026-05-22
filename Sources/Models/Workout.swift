import Foundation
import SwiftData

@Model
final class Workout {
    @Attribute(.unique) var id: UUID
    var name: String?
    var date: Date
    var startTime: Date
    var endTime: Date?
    var notes: String?
    var feelingRawValue: String?
    @Relationship(deleteRule: .cascade) var exercises: [WorkoutExercise]?
    var templateName: String?

    var duration: TimeInterval {
        guard let endTime else { return Date().timeIntervalSince(startTime) }
        return endTime.timeIntervalSince(startTime)
    }

    var feeling: WorkoutFeeling? {
        get {
            guard let raw = feelingRawValue else { return nil }
            return WorkoutFeeling(rawValue: raw)
        }
        set { feelingRawValue = newValue?.rawValue }
    }

    var totalSets: Int {
        exercises?.reduce(0) { $0 + ($1.sets?.count ?? 0) } ?? 0
    }

    var totalVolume: Double {
        exercises?.reduce(0) { total, exercise in
            total + (exercise.sets?.reduce(0) { $0 + (($1.weight ?? 0) * Double($1.reps ?? 0)) } ?? 0)
        } ?? 0
    }

    init(
        id: UUID = UUID(),
        name: String? = nil,
        date: Date = Date(),
        notes: String? = nil,
        templateName: String? = nil
    ) {
        self.id = id
        self.name = name
        self.date = date
        self.startTime = Date()
        self.notes = notes
        self.templateName = templateName
        self.exercises = []
    }
}
