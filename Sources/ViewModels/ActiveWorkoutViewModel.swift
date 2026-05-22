import SwiftUI
import SwiftData

@MainActor
@Observable
final class ActiveWorkoutViewModel {
    var workout: Workout
    var isRestTimerActive = false
    var restTimeRemaining: Int = 90
    var workoutDuration: TimeInterval = 0

    private var timerTask: Task<Void, Never>?
    private var durationTask: Task<Void, Never>?
    private let modelContext: ModelContext

    var exercises: [WorkoutExercise] {
        workout.exercises ?? []
    }

    var isWorkoutActive: Bool {
        workout.endTime == nil
    }

    init(modelContext: ModelContext, template: WorkoutTemplate? = nil, duplicateFrom: Workout? = nil, preselectedExercise: Exercise? = nil) {
        self.modelContext = modelContext

        if let duplicate = duplicateFrom {
            workout = Workout(name: duplicate.name, templateName: duplicate.templateName)
            for we in duplicate.exercises ?? [] {
                let newWE = WorkoutExercise(
                    exerciseName: we.exerciseName,
                    category: we.category,
                    sortOrder: we.sortOrder
                )
                workout.exercises?.append(newWE)
            }
        } else if let template = template {
            workout = Workout(name: template.name, templateName: template.name)
            for (index, te) in (template.exercises ?? []).enumerated() {
                let we = WorkoutExercise(
                    exerciseName: te.exerciseName,
                    category: te.category,
                    sortOrder: index
                )
                for i in 1...te.targetSets {
                    let set = ExerciseSet(
                        setNumber: i,
                        reps: te.targetRepsMin,
                        weight: te.targetWeight
                    )
                    we.sets?.append(set)
                }
                workout.exercises?.append(we)
            }
        } else if let exercise = preselectedExercise {
            workout = Workout(name: exercise.name)
            let we = WorkoutExercise(
                exerciseName: exercise.name,
                category: exercise.category
            )
            for i in 1...3 {
                we.sets?.append(ExerciseSet(setNumber: i))
            }
            workout.exercises?.append(we)
        } else {
            workout = Workout()
        }

        modelContext.insert(workout)
        try? modelContext.save()
        startDurationTimer()
    }

    // MARK: - Exercise Management

    func addExercise(name: String, category: ExerciseCategory) {
        let maxOrder = exercises.map(\.sortOrder).max() ?? -1
        let we = WorkoutExercise(exerciseName: name, category: category, sortOrder: maxOrder + 1)
        for i in 1...3 {
            we.sets?.append(ExerciseSet(setNumber: i))
        }
        workout.exercises?.append(we)
        try? modelContext.save()
    }

    func removeExercise(_ exercise: WorkoutExercise) {
        if let index = workout.exercises?.firstIndex(where: { $0.id == exercise.id }) {
            workout.exercises?.remove(at: index)
        }
        try? modelContext.save()
    }

    // MARK: - Set Management

    func addSet(to exercise: WorkoutExercise) {
        let maxNumber = exercise.sets?.map(\.setNumber).max() ?? 0
        let set = ExerciseSet(setNumber: maxNumber + 1)
        // Copy previous set's weight for convenience
        if let lastWeight = exercise.sets?.last?.weight {
            set.weight = lastWeight
        }
        exercise.sets?.append(set)
        try? modelContext.save()
    }

    func removeSet(_ set: ExerciseSet, from exercise: WorkoutExercise) {
        if let index = exercise.sets?.firstIndex(where: { $0.id == set.id }) {
            exercise.sets?.remove(at: index)
            renumberSets(for: exercise)
        }
        try? modelContext.save()
    }

    private func renumberSets(for exercise: WorkoutExercise) {
        for (index, set) in (exercise.sets ?? []).enumerated() {
            set.setNumber = index + 1
        }
    }

    func toggleSetCompleted(_ set: ExerciseSet) {
        set.isCompleted.toggle()
        try? modelContext.save()

        if set.isCompleted {
            startRestTimer()
        }
    }

    // MARK: - Rest Timer

    func startRestTimer() {
        restTimeRemaining = 90 // Default, should be from settings
        isRestTimerActive = true

        timerTask?.cancel()
        timerTask = Task {
            while restTimeRemaining > 0 && !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                restTimeRemaining -= 1
            }
            if !Task.isCancelled {
                await MainActor.run {
                    isRestTimerActive = false
                }
            }
        }
    }

    func skipRest() {
        timerTask?.cancel()
        isRestTimerActive = false
        restTimeRemaining = 90
    }

    func addRestTime(_ seconds: Int) {
        restTimeRemaining += seconds
    }

    // MARK: - Duration Timer

    private func startDurationTimer() {
        durationTask = Task {
            while !Task.isCancelled {
                workoutDuration = Date().timeIntervalSince(workout.startTime)
                try? await Task.sleep(for: .seconds(1))
            }
        }
    }

    // MARK: - Complete Workout

    func completeWorkout(notes: String? = nil, feeling: WorkoutFeeling? = nil) {
        workout.endTime = Date()
        workout.notes = notes
        workout.feeling = feeling
        timerTask?.cancel()
        durationTask?.cancel()
        isRestTimerActive = false
        try? modelContext.save()
    }

    // MARK: - Save as Template

    func saveAsTemplate(name: String) {
        let template = WorkoutTemplate(name: name)
        for we in exercises {
            let te = TemplateExercise(
                exerciseName: we.exerciseName,
                category: we.category,
                targetSets: we.sets?.count ?? 3,
                sortOrder: we.sortOrder
            )
            template.exercises?.append(te)
        }
        modelContext.insert(template)
        try? modelContext.save()
    }
}
