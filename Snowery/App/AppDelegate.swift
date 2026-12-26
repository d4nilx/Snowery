import AppKit

/// Creates the parts of the app and connects them.
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let world = World()
    private let dockReader = DockReader()
    private var dockFrame: CGRect?
    private var dockTimer: Timer?
    private var overlay: OverlayWindow?
    private var tracker: WindowTracker?
    private var cursorWatcher: CursorWatcher?

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard let screen = NSScreen.primary else { return }

        world.snowfall = savedSnowfall
        world.wantsPenguins = UserDefaults.standard.object(forKey: Self.penguinsKey) as? Bool ?? true
        world.wantsTree = UserDefaults.standard.object(forKey: Self.treeKey) as? Bool ?? Self.isTreeSeason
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
        watchDock()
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
    }

    @objc private func desktopDidChange() {
        world.desktopDidChange()
        overlay?.wake()
    }

    /// The Dock grows with every running app and minimized window, but nobody tells us about it.
    private func watchDock() {
        dockTimer = .scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.updateDock() }
        }
        // Lets the system wake up the processor less often.
        dockTimer?.tolerance = 0.3
    }

    private func updateDock() {
        let newFrame = dockReader.currentFrame()
        guard newFrame != dockFrame else { return }
        dockFrame = newFrame
        world.dockDidChange(newFrame)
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
    static let treeKey = "tree"

    /// Until the user decides, the tree stands from December 1 to January 14.
    static var isTreeSeason: Bool {
        let today = Calendar.current.dateComponents([.month, .day], from: .now)
        return today.month == 12 || (today.month == 1 && today.day ?? 0 <= 14)
    }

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

    func setTree(_ isOn: Bool) {
        world.wantsTree = isOn
        overlay?.wake()
    }

    func launchFireworks() {
        world.launchFireworks()
        overlay?.wake()
    }

    func clearSnow() {
        world.clearSnow()
        overlay?.wake()
    }
}
