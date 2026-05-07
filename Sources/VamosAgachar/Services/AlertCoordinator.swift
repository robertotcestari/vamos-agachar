import AppKit
import UserNotifications

final class AlertCoordinator: NSObject, UNUserNotificationCenterDelegate {
    private var activePanels: [NSPanel] = []

    override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    func fireSquatReminder(intervalDescription: String) {
        NSSound(named: .init("Glass"))?.play()
        showSystemNotification(intervalDescription: intervalDescription)

        DispatchQueue.main.async {
            self.showAlertOnEveryScreen()
        }
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }

    private func showSystemNotification(intervalDescription: String) {
        let content = UNMutableNotificationContent()
        content.title = "Hora dos agachamentos"
        content.body = "Já passou \(intervalDescription). Pausa rápida para se mexer."
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )

        UNUserNotificationCenter.current().add(request)
    }

    private func showAlertOnEveryScreen() {
        closeActivePanels()

        let screens = NSScreen.screens.isEmpty ? [NSScreen.main].compactMap { $0 } : NSScreen.screens

        activePanels = screens.map { screen in
            let panel = SquatReminderPanel(
                contentRect: centeredAlertRect(in: screen.visibleFrame),
                onAcknowledge: { [weak self] in
                    self?.closeActivePanels()
                }
            )

            panel.setFrame(centeredAlertRect(in: screen.visibleFrame), display: true)
            panel.orderFrontRegardless()
            return panel
        }

        NSApp.activate(ignoringOtherApps: true)
    }

    private func closeActivePanels() {
        activePanels.forEach { $0.close() }
        activePanels.removeAll()
    }

    private func centeredAlertRect(in visibleFrame: NSRect) -> NSRect {
        let size = NSSize(width: 440, height: 228)
        return NSRect(
            x: visibleFrame.midX - (size.width / 2),
            y: visibleFrame.midY - (size.height / 2),
            width: size.width,
            height: size.height
        )
    }
}

private final class SquatReminderPanel: NSPanel {
    private var onAcknowledge: () -> Void = {}

    init(contentRect: NSRect, onAcknowledge: @escaping () -> Void) {
        super.init(
            contentRect: contentRect,
            styleMask: [.titled, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )

        self.onAcknowledge = onAcknowledge
        configurePanel()
    }

    override init(
        contentRect: NSRect,
        styleMask style: NSWindow.StyleMask,
        backing backingStoreType: NSWindow.BackingStoreType,
        defer flag: Bool
    ) {
        super.init(
            contentRect: contentRect,
            styleMask: style,
            backing: backingStoreType,
            defer: flag
        )

        configurePanel()
    }

    private func configurePanel() {
        title = "Hora de agachar"
        level = .statusBar
        isReleasedWhenClosed = false
        hidesOnDeactivate = false
        collectionBehavior = [.fullScreenAuxiliary, .transient]
        titleVisibility = .hidden
        titlebarAppearsTransparent = true
        standardWindowButton(.closeButton)?.isHidden = true
        standardWindowButton(.miniaturizeButton)?.isHidden = true
        standardWindowButton(.zoomButton)?.isHidden = true
        contentView = makeContentView()
    }

    override var canBecomeKey: Bool {
        true
    }

    override func cancelOperation(_ sender: Any?) {
        onAcknowledge()
    }

    private func makeContentView() -> NSView {
        let container = NSVisualEffectView()
        container.material = .hudWindow
        container.blendingMode = .behindWindow
        container.state = .active

        let iconView = NSImageView(image: AppIcons.alert)
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconView.imageScaling = .scaleProportionallyUpOrDown

        let titleLabel = NSTextField(labelWithString: "Hora de agachar")
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = .systemFont(ofSize: 24, weight: .bold)
        titleLabel.alignment = .center
        titleLabel.textColor = .labelColor

        let messageLabel = NSTextField(
            wrappingLabelWithString: "Levanta um pouco e faz seus agachamentos. Seu corpo acabou de mandar um push notification biológico."
        )
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        messageLabel.font = .systemFont(ofSize: 14, weight: .regular)
        messageLabel.alignment = .center
        messageLabel.textColor = .secondaryLabelColor
        messageLabel.maximumNumberOfLines = 3

        let button = NSButton(title: "Já vou", target: self, action: #selector(acknowledge))
        button.translatesAutoresizingMaskIntoConstraints = false
        button.bezelStyle = .rounded
        button.keyEquivalent = "\r"
        button.controlSize = .large

        container.addSubview(iconView)
        container.addSubview(titleLabel)
        container.addSubview(messageLabel)
        container.addSubview(button)

        NSLayoutConstraint.activate([
            iconView.topAnchor.constraint(equalTo: container.topAnchor, constant: 26),
            iconView.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 64),
            iconView.heightAnchor.constraint(equalToConstant: 64),

            titleLabel.topAnchor.constraint(equalTo: iconView.bottomAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 32),
            titleLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -32),

            messageLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            messageLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 34),
            messageLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -34),

            button.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: 18),
            button.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            button.bottomAnchor.constraint(lessThanOrEqualTo: container.bottomAnchor, constant: -20),
            button.widthAnchor.constraint(greaterThanOrEqualToConstant: 96)
        ])

        return container
    }

    @objc private func acknowledge() {
        onAcknowledge()
    }
}
