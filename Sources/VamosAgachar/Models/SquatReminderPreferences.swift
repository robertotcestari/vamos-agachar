import Foundation

struct SquatReminderPreferences {
    var startMinutes: Int
    var endMinutes: Int
    var reminderIntervalMinutes: Int
    var isPaused: Bool

    static let defaultStartMinutes = 7 * 60
    static let defaultEndMinutes = 18 * 60
    static let defaultReminderIntervalMinutes = 60
    static let minReminderIntervalMinutes = 1
    static let maxReminderIntervalMinutes = 24 * 60

    static func load(from defaults: UserDefaults = .standard) -> SquatReminderPreferences {
        let hasStart = defaults.object(forKey: Keys.startMinutes) != nil
        let hasEnd = defaults.object(forKey: Keys.endMinutes) != nil
        let hasInterval = defaults.object(forKey: Keys.reminderIntervalMinutes) != nil

        return SquatReminderPreferences(
            startMinutes: hasStart ? defaults.integer(forKey: Keys.startMinutes) : defaultStartMinutes,
            endMinutes: hasEnd ? defaults.integer(forKey: Keys.endMinutes) : defaultEndMinutes,
            reminderIntervalMinutes: hasInterval
                ? clampReminderIntervalMinutes(defaults.integer(forKey: Keys.reminderIntervalMinutes))
                : defaultReminderIntervalMinutes,
            isPaused: defaults.bool(forKey: Keys.isPaused)
        )
    }

    func save(to defaults: UserDefaults = .standard) {
        defaults.set(startMinutes, forKey: Keys.startMinutes)
        defaults.set(endMinutes, forKey: Keys.endMinutes)
        defaults.set(reminderIntervalMinutes, forKey: Keys.reminderIntervalMinutes)
        defaults.set(isPaused, forKey: Keys.isPaused)
    }

    static func clampReminderIntervalMinutes(_ minutes: Int) -> Int {
        min(max(minutes, minReminderIntervalMinutes), maxReminderIntervalMinutes)
    }

    enum Keys {
        static let startMinutes = "startMinutes"
        static let endMinutes = "endMinutes"
        static let reminderIntervalMinutes = "reminderIntervalMinutes"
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
