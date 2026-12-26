import SpriteKit

/// Draws what World has decided. Has no logic of its own.
final class SnowScene: SKScene {
    private let world: World
    private let pilesNode = SKShapeNode()
    private var flakeNodes: [SKSpriteNode] = []
    private var chunkNodes: [SKSpriteNode] = []
    private var ballNodes: [SKSpriteNode] = []
    private var penguinNodes: [Penguin.ID: SKSpriteNode] = [:]
    private var penguinTextures: [Penguin.Kind: [PenguinArt.Pose: SKTexture]] = [:]
    private let treeNode = SKNode()
    private let treeSprite = SKSpriteNode()
    private var giftNodes: [SKSpriteNode] = []
    private lazy var treeTextures = ChristmasArt.treeTextures()
    private var chickNodes: [SKSpriteNode] = []
    private var chickTextures: [Int: [Chick.State: SKTexture]] = [:]
    private var sparkNodes: [SKSpriteNode] = []
    private lazy var snowTexture = makeSnowTexture()
    private lazy var ballTexture = PixelArt.texture(PixelArt.snowball, palette: [
        "o": outlineColor,
        "w": .white,
        "s": NSColor(red: 0.84, green: 0.92, blue: 0.98, alpha: 1),
    ])

    private var lastUpdate: TimeInterval?
    private var drawnSurfacesVersion = 0
    private var drawnPilesVersion = 0
    private var lastPilesDraw: TimeInterval = 0
    private var restingFrames = 0

    /// Growing snow is slow, so there is no need to redraw it every frame.
    private let pilesDrawInterval = 0.25
    /// Heights are rounded to this many points for the pixel-art look.
    private let pixelSize = 2.0

    /// Pale blue, so that white snow is visible on white windows.
    private let outlineColor = NSColor(red: 0.62, green: 0.78, blue: 0.94, alpha: 1)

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

        pilesNode.fillColor = .white
        pilesNode.strokeColor = outlineColor
        pilesNode.lineWidth = 1
        pilesNode.isAntialiased = false
        addChild(pilesNode)
        addTree()

        world.resize(to: size)
    }

    override func didChangeSize(_ oldSize: CGSize) {
        // Also called while the scene is being created, when the size is not real yet.
        guard view != nil else { return }
        world.resize(to: size)
    }

    /// Called by SpriteKit every frame, like _Process in Godot.
    override func update(_ currentTime: TimeInterval) {
        world.mouseDidMove(to: NSEvent.mouseLocation)
        world.update(deltaTime: currentTime - (lastUpdate ?? currentTime))
        lastUpdate = currentTime
        restingFrames = world.isAtRest ? restingFrames + 1 : 0

        drawSnowflakes()
        drawLooseSnow()
        drawTree(currentTime)
        drawChicks()
        drawPenguins(currentTime)
        drawSnowballs()
        drawFireworks()
        drawPilesIfNeeded(currentTime)

        // A few extra frames make sure that the last change is on the screen.
        if restingFrames > 10 {
            view?.isPaused = true
        }
    }

    /// Call after a pause, or the first step would be as long as the pause.
    func resetClock() {
        lastUpdate = nil
        restingFrames = 0
    }

    private func drawSnowflakes() {
        if flakeNodes.count != world.snowflakes.count {
            createFlakeNodes()
        }
        for (node, flake) in zip(flakeNodes, world.snowflakes) {
            node.position = flake.position
        }
    }

    /// All flakes share one texture, so the GPU can draw them in one go.
    private func createFlakeNodes() {
        flakeNodes.forEach { $0.removeFromParent() }
        flakeNodes = world.snowflakes.indices.map { index in
            let side = index.isMultiple(of: 3) ? 6.0 : 4.0
            return SKSpriteNode(texture: snowTexture, size: CGSize(width: side, height: side))
        }
        flakeNodes.forEach(addChild)
    }

    private func drawLooseSnow() {
        while chunkNodes.count < world.looseSnow.count {
            let node = SKSpriteNode(texture: snowTexture)
            chunkNodes.append(node)
            addChild(node)
        }
        for (index, node) in chunkNodes.enumerated() {
            // Unused nodes stay hidden until the next avalanche.
            node.isHidden = index >= world.looseSnow.count
            guard !node.isHidden else { continue }

            let chunk = world.looseSnow[index]
            let side = min(4 + (chunk.amount.squareRoot() / pixelSize).rounded() * pixelSize, 16)
            node.size = CGSize(width: side, height: side)
            node.position = chunk.position
        }
    }

    // MARK: - Christmas

    private func addTree() {
        // Behind the penguins.
        treeNode.zPosition = 0.5
        treeNode.isHidden = true
        treeSprite.anchorPoint = CGPoint(x: 0.5, y: 0)
        treeNode.addChild(treeSprite)

        for texture in ChristmasArt.gifts() {
            let node = SKSpriteNode(texture: texture, size: scaled(texture))
            node.anchorPoint = CGPoint(x: 0.5, y: 0)
            giftNodes.append(node)
            treeNode.addChild(node)
        }
        addChild(treeNode)
    }

    private func drawTree(_ currentTime: TimeInterval) {
        guard let position = world.treePosition else {
            treeNode.isHidden = true
            return
        }
        treeNode.isHidden = false
        treeNode.position = position
        treeSprite.texture = treeTextures[Int(currentTime * 1.5) % treeTextures.count]
        treeSprite.size = scaled(treeTextures[0])

        let stolen = world.stolenGift
        for (index, node) in giftNodes.enumerated() {
            if let stolen, stolen.index == index {
                node.position = CGPoint(x: stolen.position.x - position.x, y: stolen.position.y - position.y)
                // In front of the penguins, see zPosition of the tree.
                node.zPosition = 0.6
            } else {
                node.position = CGPoint(x: GiftTheft.giftOffsets[index], y: 0)
                node.zPosition = 0.1
            }
        }
    }

    private func drawChicks() {
        while chickNodes.count < world.chicks.count {
            let node = SKSpriteNode()
            node.anchorPoint = CGPoint(x: 0.5, y: 0)
            // In front of the presents, but behind the big penguins.
            node.zPosition = 0.8
            chickNodes.append(node)
            addChild(node)
        }
        for (index, node) in chickNodes.enumerated() {
            node.isHidden = index >= world.chicks.count
            guard !node.isHidden else { continue }

            let chick = world.chicks[index]
            let texture = chickTexture(index, state: chick.state)
            node.texture = texture
            node.size = scaled(texture)
            node.xScale = chick.direction
            node.position = CGPoint(x: chick.position.x, y: chick.position.y - pixelSize)
        }
    }

    private func chickTexture(_ index: Int, state: Chick.State) -> SKTexture {
        if let texture = chickTextures[index]?[state] { return texture }
        let scarves = ChristmasArt.chickScarves
        let texture = ChristmasArt.chickTexture(state, scarf: scarves[index % scarves.count])
        chickTextures[index, default: [:]][state] = texture
        return texture
    }

    private func drawFireworks() {
        var used = 0
        for firework in world.fireworks where !firework.isWaiting {
            let colors = ChristmasArt.fireworkColors
            let color = colors[firework.colorIndex % colors.count]
            if let rocket = firework.rocket {
                showSpark(used, at: rocket, side: 4, color: .white, opacity: 1)
                showSpark(used + 1, at: CGPoint(x: rocket.x, y: rocket.y - 8), side: 4, color: color, opacity: 0.8)
                showSpark(used + 2, at: CGPoint(x: rocket.x, y: rocket.y - 16), side: 2, color: color, opacity: 0.5)
                used += 3
            }
            for spark in firework.sparks {
                // White hot at first, then colored.
                showSpark(used, at: spark.position, side: 4, color: spark.age < 0.2 ? .white : color, opacity: spark.opacity)
                used += 1
            }
        }
        for node in sparkNodes.dropFirst(used) {
            node.isHidden = true
        }
    }

    private func showSpark(_ index: Int, at position: CGPoint, side: Double, color: NSColor, opacity: Double) {
        if index == sparkNodes.count {
            let node = SKSpriteNode()
            node.zPosition = 3
            sparkNodes.append(node)
            addChild(node)
        }
        let node = sparkNodes[index]
        node.isHidden = false
        node.color = color
        node.alpha = opacity
        node.size = CGSize(width: side, height: side)
        node.position = position
    }

    private func scaled(_ texture: SKTexture) -> CGSize {
        CGSize(width: texture.size().width * pixelSize, height: texture.size().height * pixelSize)
    }

    private func drawSnowballs() {
        let balls = world.snowballs + (world.heldSnowball.map { [$0] } ?? [])
        while ballNodes.count < balls.count {
            let node = SKSpriteNode(texture: ballTexture)
            // In front of the snow and the penguins.
            node.zPosition = 2
            ballNodes.append(node)
            addChild(node)
        }
        for (index, node) in ballNodes.enumerated() {
            node.isHidden = index >= balls.count
            guard !node.isHidden else { continue }

            let ball = balls[index]
            node.size = CGSize(width: ball.radius * 2, height: ball.radius * 2)
            node.position = ball.position
            // Rolls as far as it moves. Quarter turns keep the pixels straight.
            let turns = (ball.position.x / ball.radius / (.pi / 2)).rounded()
            node.zRotation = -turns * .pi / 2
        }
    }

    private func drawPenguins(_ currentTime: TimeInterval) {
        for (id, node) in penguinNodes where !world.penguins.contains(where: { $0.id == id }) {
            node.removeFromParent()
            penguinNodes[id] = nil
        }

        for penguin in world.penguins {
            let node = penguinNodes[penguin.id] ?? makePenguinNode(penguin)
            let pose = pose(of: penguin, at: currentTime)
            let texture = texture(for: penguin.kind, pose: pose)
            if node.texture !== texture {
                node.texture = texture
                node.size = CGSize(
                    width: texture.size().width * PenguinArt.pixelSize,
                    height: texture.size().height * PenguinArt.pixelSize
                )
            }
            // The shovel and the letters over the sleeper stick out on the right, but the body stays in place.
            let bodyWidth = pose == .special ? penguin.kind.size.width : node.size.width
            node.anchorPoint = CGPoint(x: bodyWidth / 2 / node.size.width, y: 0)
            // Letters must not be mirrored.
            node.xScale = penguin.kind == .sleeper && pose == .special ? 1 : penguin.direction
            // The feet sink into the snow a little.
            node.position = CGPoint(
                x: penguin.position.x,
                y: penguin.position.y - PenguinArt.pixelSize + bounce(of: penguin, at: currentTime)
            )
        }
    }

    /// The foreman bobs up and down with every push of the shovel.
    private func bounce(of penguin: Penguin, at currentTime: TimeInterval) -> Double {
        guard case .shoveling = penguin.state else { return 0 }
        return Int(currentTime * 5).isMultiple(of: 2) ? PenguinArt.pixelSize : 0
    }

    private func makePenguinNode(_ penguin: Penguin) -> SKSpriteNode {
        let node = SKSpriteNode()
        node.zPosition = 1
        penguinNodes[penguin.id] = node
        addChild(node)
        return node
    }

    private func pose(of penguin: Penguin, at currentTime: TimeInterval) -> PenguinArt.Pose {
        switch penguin.state {
        case .falling: return .falling
        case .lying: return .lying
        case .sitting: return penguin.kind == .sleeper ? .special : .sitting
        case .shoveling, .aiming: return .special
        case .climbing: return step(at: currentTime, perSecond: 6)
        case .going(_, let speed): return step(at: currentTime, perSecond: 2 + speed / 12)
        case .fleeing: return penguin.kind == .skater ? .standing : step(at: currentTime, perSecond: 14)
        case .walking:
            // On skates you glide.
            guard penguin.kind != .skater else { return .standing }
            // Faster penguins take more steps.
            return step(at: currentTime, perSecond: 2 + penguin.kind.speed / 12)
        }
    }

    private func step(at currentTime: TimeInterval, perSecond: Double) -> PenguinArt.Pose {
        Int(currentTime * perSecond).isMultiple(of: 2) ? .leaningLeft : .leaningRight
    }

    /// Every texture is drawn once, when it is needed for the first time.
    private func texture(for kind: Penguin.Kind, pose: PenguinArt.Pose) -> SKTexture {
        if let texture = penguinTextures[kind]?[pose] { return texture }
        let texture = PenguinArt.texture(for: kind, pose: pose)
        penguinTextures[kind, default: [:]][pose] = texture
        return texture
    }

    /// A white square with a pale blue border.
    private func makeSnowTexture() -> SKTexture {
        let image = NSImage(size: CGSize(width: 4, height: 4), flipped: false) { [outlineColor] rect in
            outlineColor.setFill()
            rect.fill()
            NSColor.white.setFill()
            rect.insetBy(dx: 1, dy: 1).fill()
            return true
        }
        let texture = SKTexture(image: image)
        texture.filteringMode = .nearest
        return texture
    }

    private func drawPilesIfNeeded(_ currentTime: TimeInterval) {
        // Moving windows must take their snow along at once, growing snow can wait.
        let surfacesMoved = world.surfacesVersion != drawnSurfacesVersion
        let pilesChanged = world.pilesVersion != drawnPilesVersion
        let isDue = currentTime - lastPilesDraw >= pilesDrawInterval || restingFrames == 1
        guard surfacesMoved || pilesChanged && isDue else { return }

        drawnSurfacesVersion = world.surfacesVersion
        drawnPilesVersion = world.pilesVersion
        lastPilesDraw = currentTime

        let path = CGMutablePath()
        for surface in world.surfaces {
            guard let pile = world.piles[surface.id] else { continue }
            addPile(pile, on: surface, to: path)
        }
        for hanging in world.hangingPiles.values {
            addPile(hanging.pile, on: hanging.surface, to: path)
        }
        pilesNode.path = path
    }

    /// Adds one closed shape for every unbroken run of columns with snow.
    private func addPile(_ pile: SnowPile, on surface: Surface, to path: CGMutablePath) {
        let bottom = surface.frame.maxY
        var isDrawing = false
        var x = surface.frame.minX

        for (height, isVisible) in zip(pile.heights, surface.visibleColumns) {
            let top = bottom + (height / pixelSize).rounded() * pixelSize

            if isVisible, top > bottom {
                if !isDrawing {
                    path.move(to: CGPoint(x: x, y: bottom))
                    isDrawing = true
                }
                path.addLine(to: CGPoint(x: x, y: top))
                path.addLine(to: CGPoint(x: x + Surface.columnWidth, y: top))
            } else if isDrawing {
                path.addLine(to: CGPoint(x: x, y: bottom))
                path.closeSubpath()
                isDrawing = false
            }
            x += Surface.columnWidth
        }

        if isDrawing {
            path.addLine(to: CGPoint(x: x, y: bottom))
            path.closeSubpath()
        }
    }
}
