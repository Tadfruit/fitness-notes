import SwiftUI
import SwiftData
import Charts

struct StatsOverviewView: View {
    @Query(sort: \Workout.date, order: .reverse) private var workouts: [Workout]

    private var thisMonthWorkouts: [Workout] {
        let start = Date().startOfMonth
        return workouts.filter { $0.date >= start }
    }

    private var totalWorkoutsThisMonth: Int {
        let days = Set(thisMonthWorkouts.map { $0.date.startOfDay })
        return days.count
    }

    private var totalVolumeThisMonth: Double {
        thisMonthWorkouts.reduce(0) { $0 + $1.totalVolume }
    }

    private var totalDurationThisMonth: TimeInterval {
        thisMonthWorkouts.reduce(0) { $0 + $1.duration }
    }

    private var streakDays: Int {
        var streak = 0
        let calendar = Calendar.current
        let sortedDays = Set(workouts.map { $0.date.startOfDay }).sorted(by: >)

        guard let firstDay = sortedDays.first else { return 0 }
        if !calendar.isDateInToday(firstDay) && !calendar.isDateInYesterday(firstDay) {
            return 0
        }

        var currentDate = calendar.startOfDay(for: Date())
        if !calendar.isDateInToday(firstDay) {
            currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate)!
        }

        for day in sortedDays {
            if calendar.isDate(day, inSameDayAs: currentDate) {
                streak += 1
                currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate)!
            } else {
                break
            }
        }
        return streak
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 统计卡片
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 12) {
                    StatBox(title: "本月训练", value: "\(totalWorkoutsThisMonth)", unit: "天", icon: "calendar")
                    StatBox(title: "连续训练", value: "\(streakDays)", unit: "天", icon: "flame")
                    StatBox(title: "本月时长", value: totalDurationThisMonth.formattedDuration, unit: "", icon: "timer")
                    StatBox(title: "本月总量", value: "\(Int(totalVolumeThisMonth))", unit: "kg", icon: "scalemass")
                }
                .padding(.horizontal)

                // 训练频率热力图
                HeatmapView(workouts: workouts)
                    .cardStyle()
                    .padding(.horizontal)

                // 周训练量趋势
                VolumeTrendView(workouts: workouts)
                    .cardStyle()
                    .padding(.horizontal)

                // 快捷工具入口
                HStack(spacing: 12) {
                    NavigationLink(destination: OneRMCalculatorView()) {
                        ToolEntryCard(title: "1RM估算", icon: "function", color: .blue)
                    }
                    NavigationLink(destination: WarmUpCalculatorView()) {
                        ToolEntryCard(title: "热身计算", icon: "flame", color: .orange)
                    }
                    NavigationLink(destination: WorkoutHistoryView()) {
                        ToolEntryCard(title: "训练历史", icon: "list.bullet", color: .green)
                    }
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .navigationTitle("统计")
    }
}

// MARK: - Subviews

private struct StatBox: View {
    let title: String
    let value: String
    let unit: String
    let icon: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundStyle(.orange)
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.title2.monospacedDigit())
                    .fontWeight(.bold)
                if !unit.isEmpty {
                    Text(unit)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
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

// MARK: - Heatmap

private struct HeatmapView: View {
    let workouts: [Workout]

    private var workoutDays: Set<Date> {
        Set(workouts.map { $0.date.startOfDay })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("训练频率")
                .font(.headline)

            let days = Date.daysInMonth()
            let columns = Array(repeating: GridItem(.flexible(), spacing: 2), count: 7)
            let weekDays = ["日", "一", "二", "三", "四", "五", "六"]

            HStack(spacing: 2) {
                ForEach(weekDays, id: \.self) { day in
                    Text(day)
                        .font(.system(size: 10))
                        .frame(maxWidth: .infinity)
                        .foregroundStyle(.secondary)
                }
            }

            LazyVGrid(columns: columns, spacing: 2) {
                ForEach(days.indices, id: \.self) { index in
                    let date = days[index]
                    if date == Date.distantPast {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(.clear)
                            .aspectRatio(1, contentMode: .fit)
                    } else {
                        let hasWorkout = workoutDays.contains(date)
                        RoundedRectangle(cornerRadius: 2)
                            .fill(hasWorkout ? Color.orange : Color(.tertiarySystemFill))
                            .aspectRatio(1, contentMode: .fit)
                    }
                }
            }
        }
    }
}

// MARK: - Volume Trend

private struct VolumeTrendView: View {
    let workouts: [Workout]

    private var weeklyData: [(week: String, volume: Double)] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: workouts) { workout -> Date in
            calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: workout.date))!
        }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M/d"

        return grouped.map { (date, workouts) in
            (formatter.string(from: date), workouts.reduce(0) { $0 + $1.totalVolume })
        }.sorted { $0.week < $1.week }.suffix(8)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("训练量趋势")
                .font(.headline)

            if weeklyData.isEmpty {
                Text("暂无数据")
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 40)
                    .frame(maxWidth: .infinity)
            } else {
                Chart(weeklyData, id: \.week) { item in
                    BarMark(
                        x: .value("周", item.week),
                        y: .value("训练量", item.volume)
                    )
                    .foregroundStyle(.orange.gradient)
                }
                .chartXAxis {
                    AxisMarks { _ in
                        AxisValueLabel()
                            .font(.system(size: 10))
                    }
                }
                .frame(height: 180)
            }
        }
    }
}

// MARK: - Tool Entry

private struct ToolEntryCard: View {
    let title: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            Text(title)
                .font(.caption)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 2)
    }
}
