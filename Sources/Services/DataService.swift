import Foundation
import SwiftData

@MainActor
final class DataService {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    // MARK: - Exercise

    func fetchExercises(category: ExerciseCategory? = nil, searchText: String = "") throws -> [Exercise] {
        var descriptor = FetchDescriptor<Exercise>(sortBy: [SortDescriptor(\.name)])

        if let category {
            descriptor.predicate = #Predicate { $0.categoryRawValue == category.rawValue }
        }

        var results = try context.fetch(descriptor)

        if !searchText.isEmpty {
            results = results.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }

        return results
    }

    func fetchAllExercises() throws -> [Exercise] {
        let descriptor = FetchDescriptor<Exercise>(sortBy: [SortDescriptor(\.name)])
        return try context.fetch(descriptor)
    }

    func saveExercise(_ exercise: Exercise) throws {
        context.insert(exercise)
        try context.save()
    }

    func deleteExercise(_ exercise: Exercise) throws {
        context.delete(exercise)
        try context.save()
    }

    func exerciseExists(name: String) throws -> Bool {
        let descriptor = FetchDescriptor<Exercise>(predicate: #Predicate { $0.name == name })
        return try context.fetchCount(descriptor) > 0
    }

    // MARK: - Workout

    func fetchWorkouts() throws -> [Workout] {
        let descriptor = FetchDescriptor<Workout>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        return try context.fetch(descriptor)
    }

    func fetchWorkouts(from startDate: Date, to endDate: Date) throws -> [Workout] {
        let descriptor = FetchDescriptor<Workout>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        let results = try context.fetch(descriptor)
        return results.filter { $0.date >= startDate && $0.date <= endDate }
    }

    func saveWorkout(_ workout: Workout) throws {
        context.insert(workout)
        try context.save()
    }

    func deleteWorkout(_ workout: Workout) throws {
        context.delete(workout)
        try context.save()
    }

    // MARK: - Template

    func fetchTemplates() throws -> [WorkoutTemplate] {
        let descriptor = FetchDescriptor<WorkoutTemplate>(sortBy: [SortDescriptor(\.updatedAt, order: .reverse)])
        return try context.fetch(descriptor)
    }

    func saveTemplate(_ template: WorkoutTemplate) throws {
        context.insert(template)
        try context.save()
    }

    func deleteTemplate(_ template: WorkoutTemplate) throws {
        context.delete(template)
        try context.save()
    }

    // MARK: - Exercise Sets

    func fetchSetsForExercise(named exerciseName: String) throws -> [ExerciseSet] {
        let allSets = try fetchAllSets()
        return allSets.filter { $0.workoutExercise?.exerciseName == exerciseName }
            .sorted { ($0.workoutExercise?.workout?.date ?? Date()) > ($1.workoutExercise?.workout?.date ?? Date()) }
    }

    private func fetchAllSets() throws -> [ExerciseSet] {
        let descriptor = FetchDescriptor<ExerciseSet>()
        return try context.fetch(descriptor)
    }
}
