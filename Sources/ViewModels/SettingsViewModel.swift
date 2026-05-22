import SwiftUI

@MainActor
@Observable
final class SettingsViewModel {
    var defaultRestTime: Int {
        didSet { UserDefaults.standard.set(defaultRestTime, forKey: "defaultRestTime") }
    }

    var useKg: Bool {
        didSet { UserDefaults.standard.set(useKg, forKey: "useKg") }
    }

    init() {
        let savedRestTime = UserDefaults.standard.integer(forKey: "defaultRestTime")
        let savedUseKg: Bool = {
            if UserDefaults.standard.object(forKey: "useKg") == nil { return true }
            return UserDefaults.standard.bool(forKey: "useKg")
        }()

        self.defaultRestTime = savedRestTime == 0 ? 90 : savedRestTime
        self.useKg = savedUseKg
    }
}
