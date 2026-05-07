import Foundation

@MainActor
final class SquatReminderScheduler: ObservableObject {
    @Published var now = Date()
    @Published var startMinutes: Int
    @Published var endMinutes: Int
    @Published var reminderIntervalMinutes: Int
    @Published private(set) var nextFireDate: Date?
    @Published private(set) var activePeriod: ActivePeriod?
    @Published private(set) var launchAtLoginEnabled = false
    @Published private(set) var launchAtLoginDetail = ""
    @Published private(set) var launchAtLoginError: String?
    @Published var isPaused: Bool {
        didSet {
            preferences.isPaused = isPaused
            preferences.save()
        }
    }

    private var preferences: SquatReminderPreferences
    private let alertCoordinator = AlertCoordinator()
    private let loginItemService = LoginItemService()
    private var timer: Timer?
    private var pausedRemaining: TimeInterval?
    private var activePeriodID: String?

    init() {
        let loaded = SquatReminderPreferences.load()
        preferences = loaded
        startMinutes = loaded.startMinutes
        endMinutes = loaded.endMinutes
        reminderIntervalMinutes = loaded.reminderIntervalMinutes
        isPaused = loaded.isPaused

        startTicker()
        evaluateSchedule(shouldFire: false)
        refreshLaunchAtLoginStatus()
    }

    deinit {
        timer?.invalidate()
    }

    var menuBarTitle: String {
        if isPaused {
            return "Agachar pausado"
        }

        guard activePeriod != nil else {
            return "Agachar fora do horário"
        }

        guard let nextFireDate else {
            return "Agachar"
        }

        return Formatters.durationUntil(nextFireDate, from: now)
    }

    var statusTitle: String {
        if isPaused {
            return "Timer pausado"
        }

        guard activePeriod != nil else {
            return "Fora do período configurado"
        }

        return "Timer ativo"
    }

    var statusDetail: String {
        if isPaused {
            return "Use Retomar para continuar recebendo alertas."
        }

        guard let activePeriod else {
            let nextStart = nextStartDate(after: now)
            return "Recomeça automaticamente às \(Formatters.clock.string(from: nextStart))."
        }

        if let nextFireDate {
            return "Próximo alerta em \(Formatters.durationUntil(nextFireDate, from: now)). Janela: \(Formatters.clock.string(from: activePeriod.start)) a \(Formatters.clock.string(from: activePeriod.end))."
        }

        return "Janela ativa até \(Formatters.clock.string(from: activePeriod.end))."
    }

    func updateStartMinutes(_ minutes: Int) {
        startMinutes = clampDayMinutes(minutes)
        preferences.startMinutes = startMinutes
        preferences.save()
        resetSchedule()
    }

    func updateEndMinutes(_ minutes: Int) {
        endMinutes = clampDayMinutes(minutes)
        preferences.endMinutes = endMinutes
        preferences.save()
        resetSchedule()
    }

    func updateReminderIntervalMinutes(_ minutes: Int) {
        reminderIntervalMinutes = SquatReminderPreferences.clampReminderIntervalMinutes(minutes)
        preferences.reminderIntervalMinutes = reminderIntervalMinutes
        preferences.save()
        resetSchedule()
    }

    func togglePause() {
        if isPaused {
            resume()
        } else {
            pause()
        }
    }

    func fireNow() {
        alertCoordinator.fireSquatReminder(intervalDescription: reminderIntervalDescription)
        if activePeriod != nil, !isPaused {
            nextFireDate = Date().addingTimeInterval(reminderInterval)
        }
    }

    func setLaunchAtLoginEnabled(_ enabled: Bool) {
        do {
            try loginItemService.setEnabled(enabled)
            launchAtLoginError = nil
        } catch {
            launchAtLoginError = error.localizedDescription
        }

        refreshLaunchAtLoginStatus()
    }

    func refreshLaunchAtLoginStatus() {
        launchAtLoginEnabled = loginItemService.isEnabled
        launchAtLoginDetail = loginItemService.statusDescription
    }

    private func pause() {
        if let nextFireDate {
            pausedRemaining = max(60, nextFireDate.timeIntervalSince(now))
        }
        isPaused = true
    }

    private func resume() {
        isPaused = false

        if activePeriod != nil {
            nextFireDate = now.addingTimeInterval(pausedRemaining ?? reminderInterval)
        } else {
            nextFireDate = nil
        }

        pausedRemaining = nil
        evaluateSchedule(shouldFire: false)
    }

    private func startTicker() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
    }

    private func tick() {
        now = Date()
        evaluateSchedule(shouldFire: true)
    }

    private func resetSchedule() {
        activePeriodID = nil
        nextFireDate = nil
        pausedRemaining = nil
        evaluateSchedule(shouldFire: false)
    }

    private func evaluateSchedule(shouldFire: Bool) {
        let period = activePeriod(containing: now)
        activePeriod = period

        guard let period else {
            activePeriodID = nil
            nextFireDate = nil
            return
        }

        if activePeriodID != period.id {
            activePeriodID = period.id
            if !isPaused {
                nextFireDate = nextReminderFireDate(in: period, after: now)
            }
        }

        guard !isPaused else {
            return
        }

        if nextFireDate == nil {
            nextFireDate = nextReminderFireDate(in: period, after: now)
        }

        guard shouldFire, let fireDate = nextFireDate, now >= fireDate else {
            return
        }

        alertCoordinator.fireSquatReminder(intervalDescription: reminderIntervalDescription)
        nextFireDate = nextReminderFireDate(in: period, after: now.addingTimeInterval(1))
    }

    private func nextReminderFireDate(in period: ActivePeriod, after date: Date) -> Date? {
        let interval = reminderInterval
        let elapsed = max(0, date.timeIntervalSince(period.start))
        let completedIntervals = floor(elapsed / interval)
        var candidate = period.start.addingTimeInterval((completedIntervals + 1) * interval)

        if candidate <= date {
            candidate = candidate.addingTimeInterval(interval)
        }

        return candidate < period.end ? candidate : nil
    }

    private func activePeriod(containing date: Date) -> ActivePeriod? {
        let candidates = [
            period(startingOn: date),
            period(startingOn: Calendar.current.date(byAdding: .day, value: -1, to: date) ?? date)
        ]

        return candidates.first { date >= $0.start && date < $0.end }
    }

    private func nextStartDate(after date: Date) -> Date {
        let today = period(startingOn: date).start
        if date < today {
            return today
        }

        return Calendar.current.date(byAdding: .day, value: 1, to: today) ?? today.addingTimeInterval(24 * 60 * 60)
    }

    private func period(startingOn date: Date) -> ActivePeriod {
        let calendar = Calendar.current
        let dayStart = calendar.startOfDay(for: date)
        let start = dayStart.addingTimeInterval(TimeInterval(startMinutes * 60))
        var end = dayStart.addingTimeInterval(TimeInterval(endMinutes * 60))

        if end <= start {
            end = calendar.date(byAdding: .day, value: 1, to: end) ?? end.addingTimeInterval(24 * 60 * 60)
        }

        return ActivePeriod(start: start, end: end)
    }

    private func clampDayMinutes(_ minutes: Int) -> Int {
        min(max(minutes, 0), (24 * 60) - 1)
    }

    private var reminderInterval: TimeInterval {
        TimeInterval(reminderIntervalMinutes * 60)
    }

    private var reminderIntervalDescription: String {
        Formatters.interval(from: reminderIntervalMinutes)
    }
}
