import SwiftUI

struct MenuBarContentView: View {
    @ObservedObject var scheduler: SquatReminderScheduler
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(scheduler.statusTitle)
                .font(.headline)

            Text(scheduler.statusDetail)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(3)
                .frame(width: 260, alignment: .leading)

            Divider()

            Button(scheduler.isPaused ? "Retomar timer" : "Pausar timer") {
                scheduler.togglePause()
            }
            .keyboardShortcut("p")

            Button("Alertar agora") {
                scheduler.fireNow()
            }

            Button("Configurações...") {
                openWindow(id: "settings")
            }
            .keyboardShortcut(",", modifiers: .command)

            Divider()

            Button("Sair") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q", modifiers: .command)
        }
        .padding(.vertical, 6)
    }
}
