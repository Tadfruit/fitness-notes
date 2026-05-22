import SwiftUI

struct WorkoutDetailView: View {
    let workout: Workout

    var body: some View {
        List {
            // 基本信息
            Section("训练信息") {
                LabeledContent("日期", value: workout.date.formattedDateTime)
                LabeledContent("时长", value: workout.duration.formattedDuration)
                LabeledContent("总组数", value: "\(workout.totalSets)")
                if let feeling = workout.feeling {
                    LabeledContent("感受", value: "\(feeling.emoji) \(feeling.rawValue)")
                }
                if let notes = workout.notes {
                    LabeledContent("笔记", value: notes)
                }
                if let templateName = workout.templateName {
                    LabeledContent("模板", value: templateName)
                }
            }

            // 动作详情
            if let exercises = workout.exercises {
                ForEach(exercises.sorted(by: { $0.sortOrder < $1.sortOrder })) { exercise in
                    Section(exercise.exerciseName) {
                        ForEach((exercise.sets ?? []).sorted(by: { $0.setNumber < $1.setNumber })) { set in
                            HStack {
                                Text("第 \(set.setNumber) 组")
                                    .font(.subheadline)
                                Spacer()
                                if let weight = set.weight, weight > 0 {
                                    Text("\(weight.formattedWeight) kg")
                                        .foregroundStyle(.secondary)
                                }
                                if let reps = set.reps, reps > 0 {
                                    Text("\(reps) 次")
                                        .foregroundStyle(.secondary)
                                }
                                if set.isWarmUp {
                                    Text("热身")
                                        .font(.caption2)
                                        .foregroundStyle(.orange)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color.orange.opacity(0.15), in: Capsule())
                                }
                            }
                        }

                        if let notes = exercise.notes {
                            Text("备注: \(notes)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            // 训练量汇总
            Section("训练量汇总") {
                LabeledContent("总训练量", value: "\(workout.totalVolume.formattedWeight) kg")
            }
        }
        .navigationTitle(workout.name ?? workout.date.formattedDate + "训练")
    }
}
