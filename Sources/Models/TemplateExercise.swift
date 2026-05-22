import Foundation
import SwiftData

@Model
final class TemplateExercise {
    @Attribute(.unique) var id: UUID
    var exerciseName: String
    var categoryRawValue: String
    var targetSets: Int
    var targetRepsMin: Int?
    var targetRepsMax: Int?
    var targetWeight: Double?
    var sortOrder: Int

    var template: WorkoutTemplate?

    var category: ExerciseCategory {
        get { ExerciseCategory(rawValue: categoryRawValue) ?? .other }
        set { categoryRawValue = newValue.rawValue }
    }

    var targetRepsDisplay: String {
        if let min = targetRepsMin, let max = targetRepsMax {
            return "\(min)-\(max) 次"
        } else if let min = targetRepsMin {
            return "\(min) 次"
        }
        return "—"
    }

    init(
        id: UUID = UUID(),
        exerciseName: String,
        category: ExerciseCategory,
        targetSets: Int = 3,
        targetRepsMin: Int? = nil,
        targetRepsMax: Int? = nil,
        targetWeight: Double? = nil,
        sortOrder: Int = 0
    ) {
        self.id = id
        self.exerciseName = exerciseName
        self.categoryRawValue = category.rawValue
        self.targetSets = targetSets
        self.targetRepsMin = targetRepsMin
        self.targetRepsMax = targetRepsMax
        self.targetWeight = targetWeight
        self.sortOrder = sortOrder
    }
}
