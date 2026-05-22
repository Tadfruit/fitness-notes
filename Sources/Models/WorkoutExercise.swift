import Foundation
import SwiftData

@Model
final class WorkoutExercise {
    @Attribute(.unique) var id: UUID
    var exerciseName: String
    var categoryRawValue: String
    var sortOrder: Int
    var notes: String?

    @Relationship(deleteRule: .cascade) var sets: [ExerciseSet]?

    var workout: Workout?

    var category: ExerciseCategory {
        get { ExerciseCategory(rawValue: categoryRawValue) ?? .other }
        set { categoryRawValue = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        exerciseName: String,
        category: ExerciseCategory,
        sortOrder: Int = 0,
        notes: String? = nil
    ) {
        self.id = id
        self.exerciseName = exerciseName
        self.categoryRawValue = category.rawValue
        self.sortOrder = sortOrder
        self.notes = notes
        self.sets = []
    }
}
