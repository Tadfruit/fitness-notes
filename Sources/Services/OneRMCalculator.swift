import Foundation

enum OneRMCalculator {
    enum Formula: String, CaseIterable {
        case epley = "Epley"
        case brzycki = "Brzycki"
        case lombardi = "Lombardi"

        var description: String {
            switch self {
            case .epley: return "Epley (5-10次最准)"
            case .brzycki: return "Brzycki (1-10次)"
            case .lombardi: return "Lombardi"
            }
        }
    }

    static func calculate(weight: Double, reps: Int, formula: Formula = .epley) -> Double {
        guard reps > 0, weight > 0 else { return 0 }

        switch formula {
        case .epley:
            return reps == 1 ? weight : weight * (1 + Double(reps) / 30.0)
        case .brzycki:
            return reps >= 37 ? weight : weight * 36.0 / Double(37 - reps)
        case .lombardi:
            return weight * pow(Double(reps), 0.1)
        }
    }

    static func calculateAll(weight: Double, reps: Int) -> [(formula: Formula, value: Double)] {
        Formula.allCases.map { ($0, calculate(weight: weight, reps: reps, formula: $0)) }
    }

    static func percentageTable(oneRM: Double) -> [(percent: Int, weight: Double, reps: Int)] {
        [
            (100, oneRM, 1),
            (95, oneRM * 0.95, 2),
            (90, oneRM * 0.90, 3),
            (85, oneRM * 0.85, 5),
            (80, oneRM * 0.80, 6),
            (75, oneRM * 0.75, 8),
            (70, oneRM * 0.70, 10),
            (65, oneRM * 0.65, 12),
            (60, oneRM * 0.60, 15),
            (50, oneRM * 0.50, 20)
        ]
    }
}
