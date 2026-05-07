import SwiftUI

struct SettingsView: View {
    @ObservedObject var scheduler: SquatReminderScheduler

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Vamos Agachar")
                    .font(.largeTitle.bold())

                Text("Receba um alerta visual e sonoro a cada \(Formatters.interval(from: scheduler.reminderIntervalMinutes)) dentro do período configurado.")
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 14) {
                IntervalPreferenceRow(
                    title: "Intervalo do timer",
                    minutes: Binding(
                        get: { scheduler.reminderIntervalMinutes },
                        set: { scheduler.updateReminderIntervalMinutes($0) }
                    )
                )

                TimePreferenceRow(
                    title: "Início diário",
                    minutes: Binding(
                        get: { scheduler.startMinutes },
                        set: { scheduler.updateStartMinutes($0) }
                    )
                )

                TimePreferenceRow(
                    title: "Fim diário",
                    minutes: Binding(
                        get: { scheduler.endMinutes },
                        set: { scheduler.updateEndMinutes($0) }
                    )
                )
            }

            Divider()

            LaunchAtLoginSection(scheduler: scheduler)

            Divider()

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(scheduler.statusTitle)
                        .font(.headline)

                    Text(scheduler.statusDetail)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                Spacer()

                Button(scheduler.isPaused ? "Retomar" : "Pausar") {
                    scheduler.togglePause()
                }
                .buttonStyle(.borderedProminent)
            }

            Spacer()
        }
        .padding(28)
        .onAppear {
            scheduler.refreshLaunchAtLoginStatus()
        }
    }
}

private struct LaunchAtLoginSection: View {
    @ObservedObject var scheduler: SquatReminderScheduler

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Toggle(
                "Abrir ao iniciar sessão",
                isOn: Binding(
                    get: { scheduler.launchAtLoginEnabled },
                    set: { scheduler.setLaunchAtLoginEnabled($0) }
                )
            )
            .font(.headline)

            Text(scheduler.launchAtLoginDetail)
                .font(.caption)
                .foregroundStyle(.secondary)

            if let launchAtLoginError = scheduler.launchAtLoginError {
                Text(launchAtLoginError)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
    }
}

private struct TimePreferenceRow: View {
    let title: String
    @Binding var minutes: Int

    var body: some View {
        HStack {
            Text(title)
                .font(.headline)

            Spacer()

            DatePicker(
                title,
                selection: dateBinding,
                displayedComponents: .hourAndMinute
            )
            .labelsHidden()
            .datePickerStyle(.field)
        }
    }

    private var dateBinding: Binding<Date> {
        Binding(
            get: {
                Calendar.current.startOfDay(for: Date()).addingTimeInterval(TimeInterval(minutes * 60))
            },
            set: { newDate in
                let components = Calendar.current.dateComponents([.hour, .minute], from: newDate)
                minutes = ((components.hour ?? 0) * 60) + (components.minute ?? 0)
            }
        )
    }
}

private struct IntervalPreferenceRow: View {
    let title: String
    @Binding var minutes: Int

    var body: some View {
        HStack {
            Text(title)
                .font(.headline)

            Spacer()

            HStack(spacing: 8) {
                TextField("Minutos", value: $minutes, format: .number)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 64)

                Text("min")
                    .foregroundStyle(.secondary)

                Stepper(
                    "Intervalo",
                    value: $minutes,
                    in: SquatReminderPreferences.minReminderIntervalMinutes...SquatReminderPreferences.maxReminderIntervalMinutes,
                    step: 5
                )
                .labelsHidden()

                Text(Formatters.interval(from: minutes))
                    .foregroundStyle(.secondary)
                    .frame(width: 72, alignment: .trailing)
            }
        }
    }
}
