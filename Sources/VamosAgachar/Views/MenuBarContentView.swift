import SwiftUI

struct MenuBarContentView: View {
    @ObservedObject var scheduler: SquatReminderScheduler

    var body: some View {
        VStack(spacing: 0) {
            formContent

            HStack {
                Spacer()
                Button {
                    NSApplication.shared.terminate(nil)
                } label: {
                    Image(systemName: "power")
                }
                .buttonStyle(.borderless)
                .help("Sair")
                .keyboardShortcut("q", modifiers: .command)
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 6)
        }
        .frame(width: 320)
        .onAppear {
            scheduler.refreshLaunchAtLoginStatus()
        }
    }

    private var formContent: some View {
        Form {
            Section {
                LabeledContent("Intervalo") {
                    IntervalPreferenceField(
                        minutes: Binding(
                            get: { scheduler.reminderIntervalMinutes },
                            set: { scheduler.updateReminderIntervalMinutes($0) }
                        )
                    )
                }

                DatePicker(
                    "Início diário",
                    selection: timeBinding(
                        get: { scheduler.startMinutes },
                        set: { scheduler.updateStartMinutes($0) }
                    ),
                    displayedComponents: .hourAndMinute
                )

                DatePicker(
                    "Fim diário",
                    selection: timeBinding(
                        get: { scheduler.endMinutes },
                        set: { scheduler.updateEndMinutes($0) }
                    ),
                    displayedComponents: .hourAndMinute
                )
            } header: {
                Text("Vamos Agachar")
                    .font(.headline)
            } footer: {
                Text("Alerta a cada \(Formatters.interval(from: scheduler.reminderIntervalMinutes)) dentro da janela configurada.")
                    .foregroundStyle(.secondary)
            }

            Section {
                Toggle(
                    "Abrir ao iniciar sessão",
                    isOn: Binding(
                        get: { scheduler.launchAtLoginEnabled },
                        set: { scheduler.setLaunchAtLoginEnabled($0) }
                    )
                )

                if let launchAtLoginError = scheduler.launchAtLoginError {
                    Text(launchAtLoginError)
                        .foregroundStyle(.red)
                }
            }

            Section {
                VStack(alignment: .leading, spacing: 2) {
                    Text(scheduler.statusTitle)
                    Text(scheduler.statusDetail)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                HStack {
                    Button {
                        scheduler.fireNow()
                    } label: {
                        Label("Alertar agora", systemImage: "bell.badge")
                    }

                    Spacer()

                    Button {
                        scheduler.togglePause()
                    } label: {
                        Label(
                            scheduler.isPaused ? "Retomar" : "Pausar",
                            systemImage: scheduler.isPaused ? "play.fill" : "pause.fill"
                        )
                    }
                    .buttonStyle(.borderedProminent)
                    .keyboardShortcut("p")
                }
            }
        }
        .formStyle(.grouped)
        .scrollDisabled(true)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, -8)
    }

    private func timeBinding(get: @escaping () -> Int, set: @escaping (Int) -> Void) -> Binding<Date> {
        Binding(
            get: {
                Calendar.current.startOfDay(for: Date()).addingTimeInterval(TimeInterval(get() * 60))
            },
            set: { newDate in
                let components = Calendar.current.dateComponents([.hour, .minute], from: newDate)
                set(((components.hour ?? 0) * 60) + (components.minute ?? 0))
            }
        )
    }
}

private struct IntervalPreferenceField: View {
    @Binding var minutes: Int

    var body: some View {
        HStack(spacing: 4) {
            TextField("Minutos", value: $minutes, format: .number)
                .labelsHidden()
                .multilineTextAlignment(.trailing)
                .frame(width: 48)

            Text("min")
                .foregroundStyle(.secondary)

            Stepper(
                "Intervalo",
                value: $minutes,
                in: SquatReminderPreferences.minReminderIntervalMinutes...SquatReminderPreferences.maxReminderIntervalMinutes,
                step: 5
            )
            .labelsHidden()
        }
    }
}
