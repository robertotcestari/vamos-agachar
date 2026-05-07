import Foundation

enum Formatters {
    static let clock: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = .current
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return formatter
    }()

    static let periodID: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = .current
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd HH:mm"
        return formatter
    }()

    static func durationUntil(_ date: Date, from now: Date) -> String {
        let remaining = max(0, Int(date.timeIntervalSince(now).rounded(.up)))
        let hours = remaining / 3600
        let minutes = (remaining % 3600) / 60
        let seconds = remaining % 60

        if hours > 0 {
            return String(format: "%dh %02dmin", hours, minutes)
        }

        if minutes > 0 {
            return String(format: "%dmin %02ds", minutes, seconds)
        }

        return String(format: "%ds", seconds)
    }

    static func time(from minutes: Int) -> String {
        let date = Calendar.current.startOfDay(for: Date()).addingTimeInterval(TimeInterval(minutes * 60))
        return clock.string(from: date)
    }

    static func interval(from minutes: Int) -> String {
        let hours = minutes / 60
        let remainingMinutes = minutes % 60

        if hours > 0, remainingMinutes > 0 {
            return "\(hours)h \(remainingMinutes)min"
        }

        if hours > 0 {
            return "\(hours)h"
        }

        return "\(minutes)min"
    }
}
