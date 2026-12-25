import AppKit

/// Creates the parts of the app and connects them.
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let world = World()
    private let dockReader = DockReader()
    private var overlay: OverlayWindow?
    private var tracker: WindowTracker?
    private var cursorWatcher: CursorWatcher?

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard let screen = NSScreen.primary else { return }

        world.snowfall = savedSnowfall
        world.wantsPenguins = UserDefaults.standard.object(forKey: Self.penguinsKey) as? Bool ?? true
        let overlay = OverlayWindow(screen: screen, scene: SnowScene(world: world))
        overlay.orderFrontRegardless()
        self.overlay = overlay

        let tracker = WindowTracker(source: SystemWindowSource()) { [world] windows, elapsed in
            world.windowsDidChange(windows, elapsed: elapsed)
            overlay.wake()
        }
        tracker.start()
        self.tracker = tracker

        updateDock()
        observeWorkspace()
        connectMouse(to: overlay)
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
        overlay?.wake()
    }

    @objc private func updateDock() {
        world.dockDidChange(dockReader.currentFrame())
        overlay?.wake()
    }

    private func connectMouse(to overlay: OverlayWindow) {
        overlay.onMouseDown = { [world, weak overlay] point in
            world.grabSnow(at: point)
            overlay?.wake()
        }
        overlay.onMouseDragged = { [world] in world.dragSnowball(to: $0) }
        overlay.onMouseUp = { [world] in world.throwSnowball() }

        let watcher = CursorWatcher(
            shouldCatch: { [world] in world.heldSnowball != nil || world.hasSnow(at: $0) },
            onChange: { [weak overlay] isCatching in overlay?.ignoresMouseEvents = !isCatching }
        )
        watcher.start()
        cursorWatcher = watcher
    }

    // MARK: - Menu

    /// The menu saves the choices under these keys.
    static let snowfallKey = "snowfall"
    static let penguinsKey = "penguins"

    private var savedSnowfall: Snowfall {
        UserDefaults.standard.string(forKey: Self.snowfallKey).flatMap(Snowfall.init) ?? .normal
    }

    func setSnowfall(_ snowfall: Snowfall) {
        world.snowfall = snowfall
        overlay?.wake()
    }

    func setPenguins(_ isOn: Bool) {
        world.wantsPenguins = isOn
        overlay?.wake()
    }

    func clearSnow() {
        world.clearSnow()
        overlay?.wake()
    }
}
