import SwiftUI
import SwiftData

struct EditExerciseView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let exercise: Exercise

    @State private var name: String
    @State private var category: ExerciseCategory
    @State private var muscleGroup: String
    @State private var notes: String

    init(exercise: Exercise) {
        self.exercise = exercise
        _name = State(initialValue: exercise.name)
        _category = State(initialValue: exercise.category)
        _muscleGroup = State(initialValue: exercise.muscleGroup ?? "")
        _notes = State(initialValue: exercise.notes ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("动作信息") {
                    TextField("动作名称", text: $name)
                    Picker("类别", selection: $category) {
                        ForEach(ExerciseCategory.allCases, id: \.self) { cat in
                            Label(cat.rawValue, systemImage: cat.iconName)
                                .tag(cat)
                        }
                    }
                    TextField("目标肌群（选填）", text: $muscleGroup)
                }

                Section("备注（选填）") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 80)
                }

                Section {
                    Button("删除动作", role: .destructive) {
                        deleteExercise()
                    }
                }
            }
            .navigationTitle("编辑动作")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func save() {
        exercise.name = name.trimmingCharacters(in: .whitespaces)
        exercise.category = category
        exercise.muscleGroup = muscleGroup.isEmpty ? nil : muscleGroup
        exercise.notes = notes.isEmpty ? nil : notes
        exercise.updatedAt = Date()
        try? modelContext.save()
        dismiss()
    }

    private func deleteExercise() {
        modelContext.delete(exercise)
        try? modelContext.save()
        dismiss()
    }
}
