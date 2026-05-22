import Foundation

enum WarmUpCalculator {
    struct WarmUpSet: Identifiable {
        let id = UUID()
        let setNumber: Int
        let percent: Int
        let weight: Double
        let reps: Int
    }

    enum Scheme: String, CaseIterable {
        case minimal = "精简"
        case standard = "标准"
        case extended = "充分"

        var percentages: [(percent: Int, reps: Int)] {
            switch self {
            case .minimal:
                return [(50, 5), (70, 3), (85, 2)]
            case .standard:
                return [(40, 8), (50, 5), (60, 5), (70, 3), (80, 2), (90, 1)]
            case .extended:
                return [(30, 10), (40, 8), (50, 5), (60, 5), (70, 3), (75, 2), (80, 2), (85, 1), (90, 1), (95, 1)]
            }
        }
    }

    static func calculate(workingWeight: Double, scheme: Scheme = .standard, barWeight: Double = 20) -> [WarmUpSet] {
        let percentages = scheme.percentages
        return percentages.enumerated().map { index, item in
            let rawWeight = workingWeight * Double(item.percent) / 100.0
            let rounded = roundToPlate(rawWeight, barWeight: barWeight)
            return WarmUpSet(
                setNumber: index + 1,
                percent: item.percent,
                weight: rounded,
                reps: item.reps
            )
        }
    }

    private static func roundToPlate(_ weight: Double, barWeight: Double) -> Double {
        let perSide = (weight - barWeight) / 2.0
        let rounded = (perSide / 2.5).rounded() * 2.5
        return max(barWeight, barWeight + rounded * 2)
    }

    /// 计算每侧需要的杠铃片
    static func calculatePlates(targetWeight: Double, barWeight: Double = 20) -> [(plate: Double, count: Int)] {
        let perSide = max(0, (targetWeight - barWeight) / 2.0)
        var remaining = perSide
        let availablePlates = [25.0, 20.0, 15.0, 10.0, 5.0, 2.5, 1.25]
        var result: [(Double, Int)] = []

        for plate in availablePlates {
            let count = Int(remaining / plate)
            if count > 0 {
                result.append((plate, count))
                remaining -= Double(count) * plate
            }
        }

        return result
    }
}
