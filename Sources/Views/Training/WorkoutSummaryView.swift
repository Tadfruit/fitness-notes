import SwiftUI

struct WorkoutSummaryView: View {
    let workout: Workout

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // 完成提示
                VStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(.green)
                    Text("训练完成！")
                        .font(.title)
                        .fontWeight(.bold)
                }
                .padding(.top, 40)

                // 统计卡片
                HStack(spacing: 16) {
                    StatCard(title: "时长", value: workout.duration.formattedDuration, icon: "timer")
                    StatCard(title: "组数", value: "\(workout.totalSets)", icon: "square.stack.3d.up")
                }
                .padding(.horizontal)

                // 动作详情
                VStack(alignment: .leading, spacing: 12) {
                    Text("训练详情")
                        .font(.headline)

                    ForEach(workout.exercises ?? []) { exercise in
                        HStack {
                            Text(exercise.exerciseName)
                                .font(.subheadline)
                            Spacer()
                            Text("\(exercise.sets?.count ?? 0) 组")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)

                        if exercise != (workout.exercises?.last ?? nil) {
                            Divider()
                        }
                    }
                }
                .padding()
                .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 12))
                .shadow(color: .black.opacity(0.05), radius: 2)
                .padding(.horizontal)
            }
        }
    }
}

private struct StatCard: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.orange)
            Text(value)
                .font(.title2.monospacedDigit())
                .fontWeight(.semibold)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 2)
    }
}
