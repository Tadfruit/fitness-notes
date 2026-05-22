import SwiftUI
import SwiftData

struct OneRMCalculatorView: View {
    @Query(sort: \Exercise.name) private var allExercises: [Exercise]
    @State private var selectedExercise: Exercise?
    @State private var weight: String = ""
    @State private var reps: String = ""
    @State private var selectedFormula: OneRMCalculator.Formula = .epley

    private var weightValue: Double { Double(weight) ?? 0 }
    private var repsValue: Int { Int(reps) ?? 0 }

    private var calculatedRM: Double {
        OneRMCalculator.calculate(weight: weightValue, reps: repsValue, formula: selectedFormula)
    }

    private var allResults: [(formula: OneRMCalculator.Formula, value: Double)] {
        OneRMCalculator.calculateAll(weight: weightValue, reps: repsValue)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 输入区域
                VStack(spacing: 16) {
                    // 动作选择（快捷填充最近的训练数据）
                    if !allExercises.isEmpty {
                        Picker("选择动作", selection: $selectedExercise) {
                            Text("手动输入").tag(nil as Exercise?)
                            ForEach(allExercises) { exercise in
                                Text(exercise.name).tag(exercise as Exercise?)
                            }
                        }
                        .pickerStyle(.menu)
                        .onChange(of: selectedExercise) { _, newExercise in
                            if let exercise = newExercise {
                                fillLatestData(for: exercise)
                            }
                        }
                    }

                    HStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("重量 (kg)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            TextField("0", text: $weight)
                                .keyboardType(.decimalPad)
                                .textFieldStyle(.roundedBorder)
                                .font(.title3.monospacedDigit())
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text("次数")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            TextField("0", text: $reps)
                                .keyboardType(.numberPad)
                                .textFieldStyle(.roundedBorder)
                                .font(.title3.monospacedDigit())
                        }
                    }
                }
                .padding()
                .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 12))
                .shadow(color: .black.opacity(0.05), radius: 2)
                .padding(.horizontal)

                // 结果
                if calculatedRM > 0 {
                    VStack(spacing: 16) {
                        Text("预估 1RM")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        Text("\(calculatedRM.formattedWeight) kg")
                            .font(.system(size: 42, weight: .bold, design: .monospaced))

                        Picker("公式", selection: $selectedFormula) {
                            ForEach(OneRMCalculator.Formula.allCases, id: \.self) { formula in
                                Text(formula.description).tag(formula)
                            }
                        }
                        .pickerStyle(.segmented)

                        // 各公式对比
                        HStack(spacing: 12) {
                            ForEach(allResults, id: \.formula) { result in
                                VStack(spacing: 4) {
                                    Text(result.formula.rawValue)
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                    Text(result.value.formattedWeight)
                                        .font(.subheadline.monospacedDigit())
                                        .fontWeight(.medium)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(
                                    result.formula == selectedFormula
                                    ? Color.orange.opacity(0.15)
                                    : Color(.secondarySystemFill),
                                    in: RoundedRectangle(cornerRadius: 8)
                                )
                            }
                        }
                    }
                    .padding()
                    .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 12))
                    .shadow(color: .black.opacity(0.05), radius: 2)
                    .padding(.horizontal)

                    // 百分比表
                    VStack(alignment: .leading, spacing: 12) {
                        Text("基于 1RM 的训练重量")
                            .font(.headline)

                        ForEach(OneRMCalculator.percentageTable(oneRM: calculatedRM), id: \.percent) { item in
                            HStack {
                                Text("\(item.percent)%")
                                    .font(.subheadline.monospacedDigit())
                                    .foregroundStyle(.secondary)
                                    .frame(width: 40, alignment: .leading)

                                Text("\(item.weight.formattedWeight) kg")
                                    .font(.subheadline.monospacedDigit())
                                    .fontWeight(.medium)

                                Spacer()

                                Text("\(item.reps) 次")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 4)

                            if item.percent != 50 {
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
            .padding(.vertical)
        }
        .navigationTitle("1RM 估算")
    }

    private func fillLatestData(for exercise: Exercise) {
        // SwiftData query for latest set data
        let context = ModelContext(try! ModelContainer(for: ExerciseSet.self))
        let descriptor = FetchDescriptor<ExerciseSet>()
        if let allSets = try? context.fetch(descriptor) {
            let relevantSets = allSets.filter {
                $0.workoutExercise?.exerciseName == exercise.name
            }.sorted {
                ($0.workoutExercise?.workout?.date ?? Date()) > ($1.workoutExercise?.workout?.date ?? Date())
            }

            if let latestSet = relevantSets.first {
                if let w = latestSet.weight {
                    weight = w.formattedWeight
                }
                if let r = latestSet.reps {
                    reps = String(r)
                }
            }
        }
    }
}
