import SwiftUI
import SwiftData

struct WorkoutHistoryView: View {
    @Query(sort: \Workout.date, order: .reverse) private var workouts: [Workout]

    var body: some View {
        List {
            if workouts.isEmpty {
                ContentUnavailableView(
                    "暂无训练记录",
                    systemImage: "figure.strengthtraining.traditional",
                    description: Text("开始你的第一次训练吧")
                )
            } else {
                ForEach(groupedByMonth, id: \.key) { month, monthWorkouts in
                    Section(month) {
                        ForEach(monthWorkouts) { workout in
                            NavigationLink(destination: WorkoutDetailView(workout: workout)) {
                                WorkoutHistoryRow(workout: workout)
                            }
                        }
                        .onDelete { indexSet in
                            deleteWorkouts(at: indexSet, in: monthWorkouts)
                        }
                    }
                }
            }
        }
        .navigationTitle("训练历史")
    }

    private var groupedByMonth: [(key: String, value: [Workout])] {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月"

        let grouped = Dictionary(grouping: workouts) { formatter.string(from: $0.date) }
        return grouped.sorted { $0.key > $1.key }
    }

    private func deleteWorkouts(at offsets: IndexSet, in workouts: [Workout]) {
        for _ in offsets {}
    }
}

private struct WorkoutHistoryRow: View {
    let workout: Workout

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(workout.name ?? "\(workout.date.formattedDate) 训练")
                    .font(.subheadline)
                    .fontWeight(.medium)

                HStack(spacing: 8) {
                    Text("\(workout.totalSets) 组")
                    Text(workout.duration.formattedDuration)
                    if let feeling = workout.feeling {
                        Text(feeling.emoji)
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            Spacer()

            if let exercises = workout.exercises {
                Text("\(exercises.count) 个动作")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}
