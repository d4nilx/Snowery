import SpriteKit

/// A transparent window above all the others. Clicks go through it, except over snow.
final class OverlayWindow: NSPanel {
    private let snowView = SKView()
    private let scene: SnowScene

    /// Like C# events, but with one listener. Points are in screen coordinates.
    var onMouseDown: ((CGPoint) -> Void)?
    var onMouseDragged: ((CGPoint) -> Void)?
    var onMouseUp: (() -> Void)?

    init(screen: NSScreen, scene: SnowScene) {
        self.scene = scene
        super.init(
            contentRect: screen.frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        ignoresMouseEvents = true

        // Above normal windows, but below the Dock and the menu bar.
        level = .floating
        // Show on every desktop, stay still in Mission Control, skip in Cmd-`.
        collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        // A panel hides by default when its app is not active, and ours never is.
        hidesOnDeactivate = false

        snowView.allowsTransparency = true
        contentView = snowView
        updateFrameRate()

        // One point in the scene is one point on the screen.
        // Must be set before presenting, or the scene keeps its initial size.
        scene.scaleMode = .resizeFill
        snowView.presentScene(scene)

        let center = NotificationCenter.default
        center.addObserver(self, selector: #selector(wake), name: NSWindow.didChangeOcclusionStateNotification, object: self)
        center.addObserver(self, selector: #selector(powerStateDidChange), name: .NSProcessInfoPowerStateDidChange, object: nil)
    }

    /// All events of the window come through here. We never become the key window,
    /// so the usual mouseDown would not be called.
    override func sendEvent(_ event: NSEvent) {
        switch event.type {
        case .leftMouseDown: onMouseDown?(convertPoint(toScreen: event.locationInWindow))
        case .leftMouseDragged: onMouseDragged?(convertPoint(toScreen: event.locationInWindow))
        case .leftMouseUp: onMouseUp?()
        default: super.sendEvent(event)
        }
    }

    /// Draws again if anyone can see it. The scene pauses itself when nothing moves.
    /// The overlay is not visible on a locked screen or behind a full-screen app.
    @objc func wake() {
        let isVisible = occlusionState.contains(.visible)
        if isVisible, snowView.isPaused {
            scene.resetClock()
        }
        snowView.isPaused = !isVisible
    }

    /// May arrive on any thread.
    @objc nonisolated private func powerStateDidChange() {
        Task { @MainActor in updateFrameRate() }
    }

    private func updateFrameRate() {
        snowView.preferredFramesPerSecond = ProcessInfo.processInfo.isLowPowerModeEnabled ? 15 : 30
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}
