import SwiftUI
import SwiftData

@main
struct FitnessTrackerApp: App {
    @StateObject private var purchaseManager = PurchaseManager()
    @AppStorage("hasLaunchedBefore") private var hasLaunchedBefore = false
    @AppStorage("firstLaunchDate") private var firstLaunchTimeInterval: Double = 0

    let modelContainer: ModelContainer

    init() {
        do {
            modelContainer = try ModelContainer(
                for: Exercise.self, Workout.self, WorkoutExercise.self,
                ExerciseSet.self, WorkoutTemplate.self, TemplateExercise.self
            )
        } catch {
            fatalError("无法创建 ModelContainer: \(error.localizedDescription)")
        }
    }

    private var isInTrialPeriod: Bool {
        if firstLaunchTimeInterval == 0 { return true }
        let firstLaunch = Date(timeIntervalSince1970: firstLaunchTimeInterval)
        let trialEnd = Calendar.current.date(byAdding: .day, value: 14, to: firstLaunch)!
        return Date() < trialEnd
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if !hasLaunchedBefore {
                    OnboardingView(hasLaunchedBefore: $hasLaunchedBefore)
                        .onAppear {
                            if firstLaunchTimeInterval == 0 {
                                firstLaunchTimeInterval = Date().timeIntervalSince1970
                            }
                        }
                } else if purchaseManager.isPurchased || isInTrialPeriod {
                    ContentView()
                        .environmentObject(purchaseManager)
                } else {
                    PaywallView(purchaseManager: purchaseManager)
                }
            }
            .onAppear {
                let context = modelContainer.mainContext
                let loader = PresetExerciseLoader(context: context)
                try? loader.loadIfNeeded()
            }
        }
        .modelContainer(modelContainer)
    }
}
