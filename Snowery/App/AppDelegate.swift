import AppKit

/// Creates the parts of the app and connects them.
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let world = World()
    private var overlay: OverlayWindow?
    private var tracker: WindowTracker?

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard let screen = NSScreen.primary else { return }

        let overlay = OverlayWindow(screen: screen, scene: SnowScene(world: world))
        overlay.orderFrontRegardless()
        self.overlay = overlay

        let tracker = WindowTracker(source: SystemWindowSource()) { [world] windows in
            world.windowsDidChange(windows)
        }
        tracker.start()
        self.tracker = tracker
    }

    /// The resolution or the set of displays has changed.
    func applicationDidChangeScreenParameters(_ notification: Notification) {
        guard let screen = NSScreen.primary else { return }
        overlay?.setFrame(screen.frame, display: true)
    }
}
