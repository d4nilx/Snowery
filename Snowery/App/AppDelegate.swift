import AppKit

/// Creates the parts of the app and connects them.
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var overlay: OverlayWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard let screen = NSScreen.primary else { return }

        let overlay = OverlayWindow(screen: screen, scene: SnowScene())
        overlay.orderFrontRegardless()
        self.overlay = overlay
    }

    /// The resolution or the set of displays has changed.
    func applicationDidChangeScreenParameters(_ notification: Notification) {
        guard let screen = NSScreen.primary else { return }
        overlay?.setFrame(screen.frame, display: true)
    }
}

private extension NSScreen {
    /// The screen with the menu bar. `NSScreen.main` is the one with keyboard focus instead.
    static var primary: NSScreen? { screens.first }
}
