import SwiftUI

struct WarmUpCalculatorView: View {
    @State private var workingWeight: String = ""
    @State private var barWeight: String = "20"
    @State private var selectedScheme: WarmUpCalculator.Scheme = .standard
    @State private var showPlateGuide = false

    private var workingWeightValue: Double { Double(workingWeight) ?? 0 }
    private var barWeightValue: Double { Double(barWeight) ?? 20 }

    private var warmUpSets: [WarmUpCalculator.WarmUpSet] {
        WarmUpCalculator.calculate(workingWeight: workingWeightValue, scheme: selectedScheme, barWeight: barWeightValue)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 输入
                VStack(spacing: 16) {
                    HStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("训练重量 (kg)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            TextField("0", text: $workingWeight)
                                .keyboardType(.decimalPad)
                                .textFieldStyle(.roundedBorder)
                                .font(.title3.monospacedDigit())
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text("杠铃杆重 (kg)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            TextField("20", text: $barWeight)
                                .keyboardType(.decimalPad)
                                .textFieldStyle(.roundedBorder)
                                .font(.title3.monospacedDigit())
                        }
                    }

                    Picker("热身方案", selection: $selectedScheme) {
                        ForEach(WarmUpCalculator.Scheme.allCases, id: \.self) { scheme in
                            Text(scheme.rawValue).tag(scheme)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                .padding()
                .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 12))
                .shadow(color: .black.opacity(0.05), radius: 2)
                .padding(.horizontal)

                // 热身组列表
                if workingWeightValue > 0 {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("热身方案")
                            .font(.headline)

                        ForEach(warmUpSets) { set in
                            HStack {
                                Text("第 \(set.setNumber) 组")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                    .frame(width: 60, alignment: .leading)

                                Text("\(set.percent)%")
                                    .font(.subheadline.monospacedDigit())
                                    .foregroundStyle(.secondary)
                                    .frame(width: 40, alignment: .leading)

                                Text("\(set.weight.formattedWeight) kg")
                                    .font(.subheadline.monospacedDigit())
                                    .fontWeight(.medium)
                                    .frame(width: 80, alignment: .leading)

                                Text("× \(set.reps) 次")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 4)

                            if set.setNumber != warmUpSets.count {
                                Divider()
                            }
                        }
                    }
                    .padding()
                    .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 12))
                    .shadow(color: .black.opacity(0.05), radius: 2)
                    .padding(.horizontal)

                    // 杠铃片配置
                    VStack(alignment: .leading, spacing: 12) {
                        Button {
                            withAnimation { showPlateGuide.toggle() }
                        } label: {
                            HStack {
                                Text("杠铃片配置（每侧）")
                                    .font(.headline)
                                    .foregroundStyle(.primary)
                                Spacer()
                                Image(systemName: showPlateGuide ? "chevron.up" : "chevron.down")
                            }
                        }

                        if showPlateGuide {
                            let plates = WarmUpCalculator.calculatePlates(targetWeight: workingWeightValue, barWeight: barWeightValue)

                            if plates.isEmpty {
                                Text("重量等于杠铃杆重量，无需加载杠铃片")
                                    .foregroundStyle(.secondary)
                            } else {
                                ForEach(plates, id: \.plate) { plate, count in
                                    HStack {
                                        Text("\(plate.formattedWeight) kg")
                                            .font(.subheadline)
                                            .frame(width: 60, alignment: .leading)
                                        Text("× \(count) 片")
                                            .font(.subheadline)
                                            .foregroundStyle(.secondary)
                                    }
                                }

                                let perSideWeight = (workingWeightValue - barWeightValue) / 2
                                Text("每侧 \(perSideWeight.formattedWeight) kg")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .padding(.top, 4)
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
        .navigationTitle("热身组计算")
    }
}
