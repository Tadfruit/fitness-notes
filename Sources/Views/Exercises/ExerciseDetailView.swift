import SwiftUI
import SwiftData

struct ExerciseDetailView: View {
    let exercise: Exercise
    @Environment(\.modelContext) private var modelContext
    @State private var showEditSheet = false
    @State private var showStartWorkout = false

    var body: some View {
        List {
            // 基本信息
            Section("基本信息") {
                LabeledContent("名称", value: exercise.name)
                LabeledContent("类别", value: exercise.category.rawValue)
                if let muscle = exercise.muscleGroup {
                    LabeledContent("目标肌群", value: muscle)
                }
                if let notes = exercise.notes {
                    LabeledContent("备注", value: notes)
                }
            }

            // 操作按钮
            Section {
                Button {
                    showStartWorkout = true
                } label: {
                    Label("开始训练此动作", systemImage: "play.fill")
                }

                if !exercise.isPreset {
                    Button {
                        showEditSheet = true
                    } label: {
                        Label("编辑动作", systemImage: "pencil")
                    }
                }
            }

            // 历史记录
            HistorySection(exerciseName: exercise.name)
        }
        .navigationTitle(exercise.name)
        .sheet(isPresented: $showEditSheet) {
            EditExerciseView(exercise: exercise)
        }
        .fullScreenCover(isPresented: $showStartWorkout) {
            ActiveWorkoutView(preselectedExercise: exercise)
        }
    }
}

private struct HistorySection: View {
    let exerciseName: String
    @Query private var exerciseSets: [ExerciseSet]
    @Query private var workoutExercises: [WorkoutExercise]

    init(exerciseName: String) {
        self.exerciseName = exerciseName
        _exerciseSets = Query(sort: \ExerciseSet.setNumber)
        _workoutExercises = Query(sort: \WorkoutExercise.sortOrder)
    }

    var filteredHistory: [(date: Date, maxWeight: Double, totalSets: Int)] {
        var history: [(Date, Double, Int)] = []
        for we in workoutExercises where we.exerciseName == exerciseName {
            if let workout = we.workout {
                let sets = exerciseSets.filter { $0.workoutExercise?.id == we.id }
                let maxWeight = sets.compactMap { $0.weight }.max() ?? 0
                history.append((workout.date, maxWeight, sets.count))
            }
        }
        return history.sorted { $0.0 > $1.0 }
    }

    var body: some View {
        Section("历史记录") {
            if filteredHistory.isEmpty {
                Text("暂无训练记录")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(filteredHistory.prefix(10), id: \.date) { item in
                    HStack {
                        Text(item.date.formattedDate)
                        Spacer()
                        if item.maxWeight > 0 {
                            Text("最大 \(item.maxWeight.formattedWeight) kg")
                                .foregroundStyle(.secondary)
                        }
                        Text("\(item.totalSets) 组")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }
}
