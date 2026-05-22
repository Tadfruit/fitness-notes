import SwiftUI
import SwiftData

struct CreateTemplateView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Exercise.name) private var allExercises: [Exercise]

    @State private var templateName = ""
    @State private var selectedExercises: [TemplateExerciseDraft] = []
    @State private var showAddExercise = false

    struct TemplateExerciseDraft: Identifiable {
        let id = UUID()
        var exerciseName: String
        var category: ExerciseCategory
        var targetSets: Int = 3
        var targetRepsMin: String = "8"
        var targetRepsMax: String = "12"
        var targetWeight: String = ""
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("模板名称") {
                    TextField("如：推日、拉日、腿日", text: $templateName)
                }

                Section {
                    ForEach(selectedExercises.indices, id: \.self) { index in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: selectedExercises[index].category.iconName)
                                    .foregroundStyle(selectedExercises[index].category.color)
                                Text(selectedExercises[index].exerciseName)
                                    .font(.headline)
                                Spacer()
                                Button {
                                    selectedExercises.remove(at: index)
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundStyle(.secondary)
                                }
                            }

                            HStack {
                                Stepper("\(selectedExercises[index].targetSets) 组", value: $selectedExercises[index].targetSets, in: 1...10)
                                    .font(.subheadline)

                                HStack {
                                    TextField("最小", text: $selectedExercises[index].targetRepsMin)
                                        .keyboardType(.numberPad)
                                        .frame(width: 40)
                                        .multilineTextAlignment(.center)
                                    Text("-")
                                    TextField("最大", text: $selectedExercises[index].targetRepsMax)
                                        .keyboardType(.numberPad)
                                        .frame(width: 40)
                                        .multilineTextAlignment(.center)
                                    Text("次")
                                }
                                .font(.subheadline)

                                TextField("重量", text: $selectedExercises[index].targetWeight)
                                    .keyboardType(.decimalPad)
                                    .frame(width: 50)
                                    .multilineTextAlignment(.center)
                                Text("kg")
                                    .font(.caption)
                            }
                            .font(.subheadline)
                        }
                    }
                    .onDelete { indexSet in
                        selectedExercises.remove(atOffsets: indexSet)
                    }
                    .onMove { source, destination in
                        selectedExercises.move(fromOffsets: source, toOffset: destination)
                    }

                    Button {
                        showAddExercise = true
                    } label: {
                        Label("添加动作", systemImage: "plus.circle")
                    }
                } header: {
                    Text("动作列表")
                }
            }
            .navigationTitle("新建模板")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { saveTemplate() }
                        .disabled(templateName.isEmpty || selectedExercises.isEmpty)
                }
                ToolbarItem(placement: .bottomBar) {
                    if !selectedExercises.isEmpty {
                        EditButton()
                    }
                }
            }
            .sheet(isPresented: $showAddExercise) {
                AddExerciseSheet { name, category in
                    selectedExercises.append(TemplateExerciseDraft(
                        exerciseName: name,
                        category: category
                    ))
                }
            }
        }
    }

    private func saveTemplate() {
        let template = WorkoutTemplate(name: templateName)
        for (index, draft) in selectedExercises.enumerated() {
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
        modelContext.insert(template)
        try? modelContext.save()
        dismiss()
    }
}
