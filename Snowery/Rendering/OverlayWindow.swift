import SpriteKit

/// A transparent window above all the others. Clicks go through it.
final class OverlayWindow: NSPanel {
    init(screen: NSScreen, scene: SKScene) {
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

        let view = SKView()
        view.allowsTransparency = true
        view.preferredFramesPerSecond = 30
        contentView = view

        // One point in the scene is one point on the screen.
        // Must be set before presenting, or the scene keeps its initial size.
        scene.scaleMode = .resizeFill
        view.presentScene(scene)
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}
