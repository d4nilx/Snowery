import AppKit

/// Creates the parts of the app and connects them.
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let world = World()
    private let dockReader = DockReader()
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

        updateDock()
        observeWorkspace()
    }

    /// The resolution, the set of displays or the size of the Dock has changed.
    func applicationDidChangeScreenParameters(_ notification: Notification) {
        guard let screen = NSScreen.primary else { return }
        overlay?.setFrame(screen.frame, display: true)
        updateDock()
    }

    /// Like subscribing to events with += in C#.
    private func observeWorkspace() {
        let center = NSWorkspace.shared.notificationCenter
        center.addObserver(self, selector: #selector(desktopDidChange), name: NSWorkspace.activeSpaceDidChangeNotification, object: nil)
        // Running apps add icons to the Dock and make it wider.
        center.addObserver(self, selector: #selector(updateDock), name: NSWorkspace.didLaunchApplicationNotification, object: nil)
        center.addObserver(self, selector: #selector(updateDock), name: NSWorkspace.didTerminateApplicationNotification, object: nil)
    }

    @objc private func desktopDidChange() {
        world.desktopDidChange()
    }

    @objc private func updateDock() {
        world.dockDidChange(dockReader.currentFrame())
    }
}
