import SwiftUI

@main
struct VamosAgacharApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var scheduler = SquatReminderScheduler()

    var body: some Scene {
        MenuBarExtra {
            MenuBarContentView(scheduler: scheduler)
        } label: {
            HStack(spacing: 4) {
                Image(nsImage: AppIcons.menuBar)
                Text(scheduler.menuBarTitle)
            }
        }
        .menuBarExtraStyle(.menu)

        Window("Configurações", id: "settings") {
            SettingsView(scheduler: scheduler)
                .frame(width: 440, height: 430)
        }
        .windowResizability(.contentSize)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
    }
}
