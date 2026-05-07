import AppKit

enum AppIcons {
    static var menuBar: NSImage {
        let image = loadPNG(named: "squat-menubar") ?? NSImage(systemSymbolName: "figure.strengthtraining.functional", accessibilityDescription: "Agachamento") ?? NSImage()
        image.size = NSSize(width: 18, height: 18)
        image.isTemplate = true
        return image
    }

    static var alert: NSImage {
        let image = loadPNG(named: "squat-alert") ?? NSImage(systemSymbolName: "figure.strengthtraining.functional", accessibilityDescription: "Agachamento") ?? NSImage()
        image.size = NSSize(width: 96, height: 96)
        image.isTemplate = false
        return image
    }

    private static func loadPNG(named name: String) -> NSImage? {
        guard let url = Bundle.module.url(forResource: name, withExtension: "png") else {
            return nil
        }

        return NSImage(contentsOf: url)
    }
}
