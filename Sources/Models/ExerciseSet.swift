import Foundation
import SwiftData

@Model
final class ExerciseSet {
    @Attribute(.unique) var id: UUID
    var setNumber: Int
    var reps: Int?
    var weight: Double?
    var duration: TimeInterval?
    var distance: Double?
    var isWarmUp: Bool
    var isCompleted: Bool
    var rpe: Double?
    var notes: String?

    var workoutExercise: WorkoutExercise?

    var volume: Double {
        (weight ?? 0) * Double(reps ?? 0)
    }

    init(
        id: UUID = UUID(),
        setNumber: Int = 1,
        reps: Int? = nil,
        weight: Double? = nil,
        duration: TimeInterval? = nil,
        distance: Double? = nil,
        isWarmUp: Bool = false,
        isCompleted: Bool = false,
        rpe: Double? = nil,
        notes: String? = nil
    ) {
        self.id = id
        self.setNumber = setNumber
        self.reps = reps
        self.weight = weight
        self.duration = duration
        self.distance = distance
        self.isWarmUp = isWarmUp
        self.isCompleted = isCompleted
        self.rpe = rpe
        self.notes = notes
    }
}
