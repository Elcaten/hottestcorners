import Foundation

// MARK: - Values

extension UserDefaults {

    static var isPaused: Bool { standard.bool(forKey: "isPaused") }
    static func setPaused(_ paused: Bool) {
        standard.setValue(paused, forKey: "isPaused")
    }
}
