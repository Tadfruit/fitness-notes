import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    @AppStorage("firstLaunchDate") private var firstLaunchTimeInterval: Double = 0

    private var trialDaysLeft: Int {
        let firstLaunch = Date(timeIntervalSince1970: firstLaunchTimeInterval)
        let trialEnd = Calendar.current.date(byAdding: .day, value: 14, to: firstLaunch)!
        let remaining = Calendar.current.dateComponents([.day], from: Date(), to: trialEnd).day ?? 0
        return max(0, remaining)
    }

    var body: some View {
        ZStack(alignment: .top) {
            TabView(selection: $selectedTab) {
                NavigationStack {
                    StartWorkoutView()
                }
                .tabItem {
                    Label("训练", systemImage: "flame.fill")
                }
                .tag(0)

                NavigationStack {
                    ExerciseListView()
                }
                .tabItem {
                    Label("动作库", systemImage: "dumbbell.fill")
                }
                .tag(1)

                NavigationStack {
                    TemplateListView()
                }
                .tabItem {
                    Label("计划", systemImage: "list.bullet.clipboard.fill")
                }
                .tag(2)

                NavigationStack {
                    StatsOverviewView()
                }
                .tabItem {
                    Label("统计", systemImage: "chart.bar.fill")
                }
                .tag(3)

                NavigationStack {
                    SettingsView()
                }
                .tabItem {
                    Label("我的", systemImage: "person.fill")
                }
                .tag(4)
            }
            .tint(.appPrimary)

            // 试用期提示条
            if trialDaysLeft > 0 {
                VStack {
                    HStack {
                        Image(systemName: "gift.fill")
                            .font(.caption)
                        Text("试用期还剩 \(trialDaysLeft) 天")
                            .font(.caption)
                            .fontWeight(.medium)
                        Spacer()
                        Text("¥38 终身买断")
                            .font(.caption2)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.orange.opacity(0.2), in: Capsule())
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.orange, in: RoundedRectangle(cornerRadius: 8))
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                    Spacer()
                }
                .zIndex(1)
            }
        }
    }
}
