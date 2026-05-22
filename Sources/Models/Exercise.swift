import Foundation
import SwiftData

@Model
final class Exercise {
    @Attribute(.unique) var id: UUID
    var name: String
    var categoryRawValue: String
    var muscleGroup: String?
    var isPreset: Bool
    var notes: String?
    var createdAt: Date
    var updatedAt: Date

    var category: ExerciseCategory {
        get { ExerciseCategory(rawValue: categoryRawValue) ?? .other }
        set { categoryRawValue = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        name: String,
        category: ExerciseCategory,
        muscleGroup: String? = nil,
        isPreset: Bool = false,
        notes: String? = nil
    ) {
        self.id = id
        self.name = name
        self.categoryRawValue = category.rawValue
        self.muscleGroup = muscleGroup
        self.isPreset = isPreset
        self.notes = notes
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}
