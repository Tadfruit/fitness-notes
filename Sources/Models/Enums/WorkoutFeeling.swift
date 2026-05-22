import Foundation

enum WorkoutFeeling: String, Codable, CaseIterable {
    case great = "超棒"
    case good = "不错"
    case normal = "一般"
    case tired = "疲劳"
    case bad = "很差"

    var emoji: String {
        switch self {
        case .great: return "🔥"
        case .good: return "💪"
        case .normal: return "👌"
        case .tired: return "😮‍💨"
        case .bad: return "😞"
        }
    }
}
