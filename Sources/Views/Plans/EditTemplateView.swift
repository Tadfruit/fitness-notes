import SwiftUI
import SwiftData

struct EditTemplateView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let template: WorkoutTemplate

    @State private var templateName: String
    @State private var exercises: [TemplateExerciseDraft]

    struct TemplateExerciseDraft: Identifiable {
        let id: UUID
        var exerciseName: String
        var category: ExerciseCategory
        var targetSets: Int
        var targetRepsMin: String
        var targetRepsMax: String
        var targetWeight: String
    }

    init(template: WorkoutTemplate) {
        self.template = template
        _templateName = State(initialValue: template.name)

        let drafts = (template.exercises ?? []).map { te in
            TemplateExerciseDraft(
                id: te.id,
                exerciseName: te.exerciseName,
                category: te.category,
                targetSets: te.targetSets,
                targetRepsMin: te.targetRepsMin.map(String.init) ?? "",
                targetRepsMax: te.targetRepsMax.map(String.init) ?? "",
                targetWeight: te.targetWeight.map { String($0.formattedWeight) } ?? ""
            )
        }
        _exercises = State(initialValue: drafts)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("模板名称") {
                    TextField("模板名称", text: $templateName)
                }

                Section("动作列表") {
                    ForEach(exercises.indices, id: \.self) { index in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(exercises[index].exerciseName)
                                .font(.headline)

                            HStack {
                                Stepper("\(exercises[index].targetSets) 组", value: $exercises[index].targetSets, in: 1...10)
                                    .font(.subheadline)

                                TextField("最小", text: $exercises[index].targetRepsMin)
                                    .keyboardType(.numberPad)
                                    .frame(width: 40)
                                    .multilineTextAlignment(.center)
                                Text("-")
                                TextField("最大", text: $exercises[index].targetRepsMax)
                                    .keyboardType(.numberPad)
                                    .frame(width: 40)
                                    .multilineTextAlignment(.center)
                                Text("次")
                            }
                            .font(.subheadline)
                        }
                    }
                    .onDelete { indexSet in
                        exercises.remove(atOffsets: indexSet)
                    }
                }

                Section {
                    Button("删除模板", role: .destructive) {
                        modelContext.delete(template)
                        try? modelContext.save()
                        dismiss()
                    }
                }
            }
            .navigationTitle("编辑模板")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { saveTemplate() }
                        .disabled(templateName.isEmpty)
                }
            }
        }
    }

    private func saveTemplate() {
        template.name = templateName
        template.updatedAt = Date()

        // Remove existing exercises
        if let existing = template.exercises {
            for te in existing {
                modelContext.delete(te)
            }
        }

        // Add updated exercises
        for (index, draft) in exercises.enumerated() {
            let te = TemplateExercise(
                exerciseName: draft.exerciseName,
                category: draft.category,
                targetSets: draft.targetSets,
                targetRepsMin: Int(draft.targetRepsMin),
                targetRepsMax: Int(draft.targetRepsMax),
                targetWeight: Double(draft.targetWeight),
                sortOrder: index
            )
            template.exercises?.append(te)
        }

        try? modelContext.save()
        dismiss()
    }
}
