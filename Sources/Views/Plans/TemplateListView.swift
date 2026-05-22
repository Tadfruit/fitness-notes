import SwiftUI
import SwiftData

struct TemplateListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WorkoutTemplate.updatedAt, order: .reverse) private var templates: [WorkoutTemplate]
    @State private var showCreateSheet = false
    @State private var selectedTemplate: WorkoutTemplate?
    @State private var showStartWorkout = false

    var body: some View {
        List {
            if templates.isEmpty {
                ContentUnavailableView(
                    "暂无训练模板",
                    systemImage: "list.bullet.clipboard",
                    description: Text("创建训练计划模板，\n如推拉腿分化训练")
                )
            } else {
                Section {
                    ForEach(templates) { template in
                        Button {
                            selectedTemplate = template
                            showStartWorkout = true
                        } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(template.name)
                                    .font(.headline)

                                if let exercises = template.exercises {
                                    HStack(spacing: 12) {
                                        Text("\(exercises.count) 个动作")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)

                                        let totalSets = exercises.reduce(0) { $0 + $1.targetSets }
                                        Text("共 \(totalSets) 组")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                        .buttonStyle(.plain)
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            modelContext.delete(templates[index])
                        }
                        try? modelContext.save()
                    }
                }
            }
        }
        .navigationTitle("训练计划")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showCreateSheet = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showCreateSheet) {
            CreateTemplateView()
        }
        .fullScreenCover(isPresented: $showStartWorkout) {
            if let template = selectedTemplate {
                ActiveWorkoutView(template: template)
            }
        }
    }
}
