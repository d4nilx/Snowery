import SpriteKit

/// Draws what World has decided. Has no logic of its own.
final class SnowScene: SKScene {
    private let world: World

    #if DEBUG
    private let outlines = SKShapeNode()
    private var outlinedWindows: [WindowInfo] = []
    #endif

    init(world: World) {
        self.world = world
        // The real size comes from the view, see scaleMode in OverlayWindow.
        super.init(size: CGSize(width: 1, height: 1))
    }

    /// SKScene requires it for loading from a file, which we never do.
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func didMove(to view: SKView) {
        backgroundColor = .clear

        #if DEBUG
        outlines.strokeColor = .cyan
        outlines.lineWidth = 2
        addChild(outlines)
        #endif
    }

    /// Called by SpriteKit every frame, like _Process in Godot.
    override func update(_ currentTime: TimeInterval) {
        // TODO(#6): update World and redraw the snow

        #if DEBUG
        updateOutlines()
        #endif
    }

    #if DEBUG
    /// Shows which windows we see until there is snow to look at.
    private func updateOutlines() {
        guard world.windows != outlinedWindows else { return }
        outlinedWindows = world.windows

        let path = CGMutablePath()
        path.addRects(world.windows.map(\.frame))
        outlines.path = path
    }
    #endif
}
