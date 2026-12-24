import SpriteKit

/// Draws what World has decided. Has no logic of its own.
final class SnowScene: SKScene {
    #if DEBUG
    private let debugBorder = SKShapeNode()
    #endif

    override func didMove(to view: SKView) {
        backgroundColor = .clear

        #if DEBUG
        debugBorder.strokeColor = .cyan
        debugBorder.lineWidth = 4
        addChild(debugBorder)
        updateDebugBorder()
        #endif
    }

    override func didChangeSize(_ oldSize: CGSize) {
        #if DEBUG
        updateDebugBorder()
        #endif
    }

    #if DEBUG
    /// Shows where the overlay is until there is snow to look at.
    private func updateDebugBorder() {
        debugBorder.path = CGPath(rect: CGRect(origin: .zero, size: size).insetBy(dx: 2, dy: 2), transform: nil)
    }
    #endif

    // TODO(#6): in update(_:), update World and redraw the snow
}
