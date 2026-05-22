import SwiftUI

extension Color {
    static let appPrimary = Color.orange
    static let appSecondary = Color.blue

    static let strengthColor = Color.red
    static let machineColor = Color.blue
    static let bodyweightColor = Color.green
    static let cardioColor = Color.orange
    static let flexibilityColor = Color.purple
    static let otherColor = Color.gray

    static let feelingGreat = Color.red
    static let feelingGood = Color.orange
    static let feelingNormal = Color.yellow
    static let feelingTired = Color.blue
    static let feelingBad = Color.gray
}

extension View {
    func cardStyle() -> some View {
        self
            .padding()
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 2)
    }
}
