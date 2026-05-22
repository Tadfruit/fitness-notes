import SwiftUI
import SwiftData

struct StartWorkoutView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Workout.date, order: .reverse) private var recentWorkouts: [Workout]
    @Query(sort: \WorkoutTemplate.updatedAt, order: .reverse) private var templates: [WorkoutTemplate]
    @State private var showFreeWorkout = false
    @State private var selectedTemplate: WorkoutTemplate?
    @State private var duplicateWorkout: Workout?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // 快速开始按钮
                Button {
                    showFreeWorkout = true
                } label: {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                        Text("自由训练")
                            .font(.headline)
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    .foregroundStyle(.white)
                    .padding()
                    .background(Color.orange, in: RoundedRectangle(cornerRadius: 12))
                }
                .padding(.horizontal)

                // 最近模板
                if !templates.isEmpty {
                    SectionHeader(title: "训练模板", action: {})
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(templates) { template in
                                TemplateCard(template: template) {
                                    selectedTemplate = template
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }

                // 最近训练
                if !recentWorkouts.isEmpty {
                    SectionHeader(title: "最近训练", action: {})
                    VStack(spacing: 8) {
                        ForEach(recentWorkouts.prefix(5)) { workout in
                            RecentWorkoutRow(workout: workout) {
                                duplicateWorkout = workout
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.vertical)
        }
        .navigationTitle("训练")
        .fullScreenCover(isPresented: $showFreeWorkout) {
            ActiveWorkoutView()
        }
        .fullScreenCover(item: $selectedTemplate) { template in
            ActiveWorkoutView(template: template)
        }
        .fullScreenCover(item: $duplicateWorkout) { workout in
            ActiveWorkoutView(duplicateFrom: workout)
        }
    }
}

// MARK: - Subviews

private struct SectionHeader: View {
    let title: String
    let action: () -> Void

    var body: some View {
        HStack {
            Text(title)
                .font(.headline)
            Spacer()
            Button("查看全部", action: action)
                .font(.subheadline)
        }
        .padding(.horizontal)
    }
}

private struct TemplateCard: View {
    let template: WorkoutTemplate
    let onTap: () -> Void
    @State private var showStart = false

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                Text(template.name)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Text("\(template.exercises?.count ?? 0) 个动作")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding()
            .frame(width: 140, alignment: .leading)
            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
        }
    }
}

private struct RecentWorkoutRow: View {
    let workout: Workout
    let onDuplicate: () -> Void

    var body: some View {
        NavigationLink(destination: WorkoutDetailView(workout: workout)) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(workout.name ?? workout.date.formattedDate + "训练")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Text("\(workout.totalSets) 组 · \(workout.duration.formattedDuration)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button {
                    onDuplicate()
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(.plain)
    }
}
