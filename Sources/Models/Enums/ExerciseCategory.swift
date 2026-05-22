import Foundation
import SwiftUI

enum ExerciseCategory: String, Codable, CaseIterable {
    case strength = "力量训练"
    case machine = "器械训练"
    case bodyweight = "自重训练"
    case cardio = "有氧运动"
    case flexibility = "柔韧性"
    case other = "其他"

    var iconName: String {
        switch self {
        case .strength: return "dumbbell.fill"
        case .machine: return "figure.strengthtraining.traditional"
        case .bodyweight: return "figure.core.training"
        case .cardio: return "figure.run"
        case .flexibility: return "figure.yoga"
        case .other: return "circle.grid.3x3.fill"
        }
    }

    var color: Color {
        switch self {
        case .strength: return .red
        case .machine: return .blue
        case .bodyweight: return .green
        case .cardio: return .orange
        case .flexibility: return .purple
        case .other: return .gray
        }
    }
}
