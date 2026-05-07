import Foundation

struct SquatReminderPreferences {
    var startMinutes: Int
    var endMinutes: Int
    var isPaused: Bool

    static let defaultStartMinutes = 7 * 60
    static let defaultEndMinutes = 18 * 60
    static let reminderInterval: TimeInterval = 60 * 60

    static func load(from defaults: UserDefaults = .standard) -> SquatReminderPreferences {
        let hasStart = defaults.object(forKey: Keys.startMinutes) != nil
        let hasEnd = defaults.object(forKey: Keys.endMinutes) != nil

        return SquatReminderPreferences(
            startMinutes: hasStart ? defaults.integer(forKey: Keys.startMinutes) : defaultStartMinutes,
            endMinutes: hasEnd ? defaults.integer(forKey: Keys.endMinutes) : defaultEndMinutes,
            isPaused: defaults.bool(forKey: Keys.isPaused)
        )
    }

    func save(to defaults: UserDefaults = .standard) {
        defaults.set(startMinutes, forKey: Keys.startMinutes)
        defaults.set(endMinutes, forKey: Keys.endMinutes)
        defaults.set(isPaused, forKey: Keys.isPaused)
    }

    enum Keys {
        static let startMinutes = "startMinutes"
        static let endMinutes = "endMinutes"
        static let isPaused = "isPaused"
    }
}

struct ActivePeriod: Equatable {
    let start: Date
    let end: Date

    var id: String {
        Formatters.periodID.string(from: start)
    }
}
