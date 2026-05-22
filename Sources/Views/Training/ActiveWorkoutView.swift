import SwiftUI
import SwiftData

struct ActiveWorkoutView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    // Configuration
    private let configTemplate: WorkoutTemplate?
    private let configDuplicateFrom: Workout?
    private let configPreselectedExercise: Exercise?

    @State private var viewModel: ActiveWorkoutViewModel?
    @State private var showAddExercise = false
    @State private var showCompleteAlert = false
    @State private var showSaveTemplate = false
    @State private var templateName = ""
    @State private var workoutNotes = ""
    @State private var selectedFeeling: WorkoutFeeling?

    init(template: WorkoutTemplate? = nil, duplicateFrom: Workout? = nil, preselectedExercise: Exercise? = nil) {
        configTemplate = template
        configDuplicateFrom = duplicateFrom
        configPreselectedExercise = preselectedExercise
    }

    var body: some View {
        Group {
            if let viewModel {
                workoutContent(viewModel)
            } else {
                ProgressView()
                    .task {
                        viewModel = ActiveWorkoutViewModel(
                            modelContext: modelContext,
                            template: configTemplate,
                            duplicateFrom: configDuplicateFrom,
                            preselectedExercise: configPreselectedExercise
                        )
                    }
            }
        }
    }

    private func workoutContent(_ vm: ActiveWorkoutViewModel) -> some View {
        @Bindable var vm = vm

        return ZStack {
            ScrollView {
                VStack(spacing: 16) {
                    timerHeader(vm)

                    ForEach(vm.exercises.sorted(by: { $0.sortOrder < $1.sortOrder })) { exercise in
                        ExerciseSection(
                            exercise: exercise,
                            onAddSet: { vm.addSet(to: exercise) },
                            onRemoveSet: { set in vm.removeSet(set, from: exercise) },
                            onToggleSet: { vm.toggleSetCompleted($0) },
                            onDelete: { vm.removeExercise(exercise) }
                        )
                    }

                    Button {
                        showAddExercise = true
                    } label: {
                        Label("添加动作", systemImage: "plus.circle")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(.horizontal)

                    Button {
                        showCompleteAlert = true
                    } label: {
                        Text("完成训练")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green, in: RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 100)
                }
                .padding(.vertical)
            }

            if vm.isRestTimerActive {
                RestTimerView(
                    timeRemaining: vm.restTimeRemaining,
                    onSkip: { vm.skipRest() },
                    onAddTime: { vm.addRestTime(15) }
                )
            }
        }
        .navigationTitle(vm.workout.name ?? "训练中")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("取消") { dismiss() }
            }
        }
        .sheet(isPresented: $showAddExercise) {
            AddExerciseSheet { name, category in
                vm.addExercise(name: name, category: category)
            }
        }
        .alert("完成训练", isPresented: $showCompleteAlert) {
            completeAlertContent(vm)
        } message: {
            Text("总组数: \(vm.workout.totalSets)\n时长: \(vm.workoutDuration.formattedDuration)")
        }
        .alert("保存为模板", isPresented: $showSaveTemplate) {
            TextField("模板名称", text: $templateName)
            Button("保存") {
                vm.saveAsTemplate(name: templateName)
                templateName = ""
            }
            Button("取消", role: .cancel) {}
        }
    }

    private func timerHeader(_ vm: ActiveWorkoutViewModel) -> some View {
        HStack {
            Image(systemName: "timer")
            Text(vm.workoutDuration.formattedDuration)
                .font(.title2.monospacedDigit())
                .fontWeight(.medium)
            Spacer()
            Text("\(vm.workout.totalSets) 组")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial)
    }

    @ViewBuilder
    private func completeAlertContent(_ vm: ActiveWorkoutViewModel) -> some View {
        TextField("训练笔记（选填）", text: $workoutNotes)

        Picker("感受", selection: $selectedFeeling) {
            Text("不选").tag(nil as WorkoutFeeling?)
            ForEach(WorkoutFeeling.allCases, id: \.self) { feeling in
                Text("\(feeling.emoji) \(feeling.rawValue)").tag(feeling as WorkoutFeeling?)
            }
        }

        Button("保存为模板") {
            showSaveTemplate = true
        }

        Button("完成") {
            vm.completeWorkout(notes: workoutNotes.isEmpty ? nil : workoutNotes, feeling: selectedFeeling)
            dismiss()
        }
        Button("继续训练", role: .cancel) {}
    }
}

// MARK: - Exercise Section

private struct ExerciseSection: View {
    let exercise: WorkoutExercise
    let onAddSet: () -> Void
    let onRemoveSet: (ExerciseSet) -> Void
    let onToggleSet: (ExerciseSet) -> Void
    let onDelete: () -> Void

    @State private var isExpanded = true

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Button {
                    withAnimation { isExpanded.toggle() }
                } label: {
                    HStack {
                        Image(systemName: exercise.category.iconName)
                            .foregroundStyle(exercise.category.color)
                        Text(exercise.exerciseName)
                            .font(.headline)
                        Spacer()
                        Text("\(exercise.sets?.filter(\.isCompleted).count ?? 0)/\(exercise.sets?.count ?? 0)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Image(systemName: isExpanded ? "chevron.down" : "chevron.right")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .buttonStyle(.plain)

                Button(role: .destructive) {
                    onDelete()
                } label: {
                    Image(systemName: "trash")
                        .font(.caption)
                }
            }
            .padding(.horizontal)

            if isExpanded {
                HStack(spacing: 8) {
                    Text("组").frame(width: 24).font(.caption).foregroundStyle(.secondary)
                    Text("重量(kg)").font(.caption).foregroundStyle(.secondary)
                    Spacer()
                    Text("次数").font(.caption).foregroundStyle(.secondary)
                    Spacer()
                    Text("完成").font(.caption).foregroundStyle(.secondary)
                }
                .padding(.horizontal)

                Divider()

                ForEach((exercise.sets ?? []).sorted(by: { $0.setNumber < $1.setNumber })) { set in
                    SetInputRow(
                        set: set,
                        onToggle: { onToggleSet(set) },
                        onDelete: exercise.sets?.count ?? 0 > 1 ? { onRemoveSet(set) } : nil
                    )
                }

                Button {
                    onAddSet()
                } label: {
                    Label("添加组", systemImage: "plus")
                        .font(.subheadline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }
                .padding(.horizontal)
            }
        }
        .padding(.vertical, 8)
        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
        .padding(.horizontal)
    }
}

// MARK: - Set Input Row

struct SetInputRow: View {
    @Bindable var set: ExerciseSet
    let onToggle: () -> Void
    var onDelete: (() -> Void)?

    @State private var weightText: String
    @State private var repsText: String

    init(set: ExerciseSet, onToggle: @escaping () -> Void, onDelete: (() -> Void)? = nil) {
        self.set = set
        self.onToggle = onToggle
        self.onDelete = onDelete
        _weightText = State(initialValue: set.weight.map { String($0.formattedWeight) } ?? "")
        _repsText = State(initialValue: set.reps.map { String($0) } ?? "")
    }

    var body: some View {
        HStack(spacing: 8) {
            Text("\(set.setNumber)")
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(.secondary)
                .frame(width: 24)

            TextField("0", text: $weightText)
                .keyboardType(.decimalPad)
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .background(Color(.secondarySystemFill), in: RoundedRectangle(cornerRadius: 8))
                .onChange(of: weightText) { _, newValue in
                    set.weight = Double(newValue)
                }
                .disabled(set.isCompleted)

            TextField("0", text: $repsText)
                .keyboardType(.numberPad)
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .background(Color(.secondarySystemFill), in: RoundedRectangle(cornerRadius: 8))
                .onChange(of: repsText) { _, newValue in
                    set.reps = Int(newValue)
                }
                .disabled(set.isCompleted)

            Button(action: onToggle) {
                Image(systemName: set.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(set.isCompleted ? .green : .secondary)
            }
            .buttonStyle(.plain)

            if let onDelete {
                Button(action: onDelete) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(.secondary.opacity(0.5))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal)
        .opacity(set.isCompleted ? 0.6 : 1.0)
    }
}
