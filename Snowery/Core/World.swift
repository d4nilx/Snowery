import CoreGraphics
import Foundation

/// The whole state of the game. Knows nothing about AppKit or SpriteKit.
final class World {
    /// A pile whose window has just disappeared.
    struct HangingPile {
        let surface: Surface
        let pile: SnowPile
        var age: TimeInterval = 0
    }

    private(set) var windows: [WindowInfo] = []
    /// Everything snow can lie on, from front to back.
    private(set) var surfaces: [Surface] = []
    private(set) var piles: [Surface.ID: SnowPile] = [:]
    private(set) var snowflakes: [Snowflake] = []
    private(set) var looseSnow: [LooseSnow] = []
    private(set) var snowballs: [Snowball] = []
    /// The ball that the user is rolling right now.
    private(set) var heldSnowball: Snowball?
    private(set) var penguins: [Penguin] = []
    /// What every penguin stands on. Falling penguins are not in here.
    private var penguinSurfaces: [Penguin.ID: Surface.ID] = [:]

    /// Piles that wait to learn if their window is gone or just on another desktop.
    private(set) var hangingPiles: [Surface.ID: HangingPile] = [:]
    /// Piles of windows on other desktops. They come back together with the window.
    private var awayPiles: [Surface.ID: HangingPile] = [:]

    /// Goes up when surfaces move, so the snow on them must be redrawn at once.
    private(set) var surfacesVersion = 0
    /// Goes up when the piles look different.
    private(set) var pilesVersion = 0

    private var size = CGSize.zero
    private var dockFrame: CGRect?
    private var cursor = CGPoint.zero

    private var time: TimeInterval = 0
    private var lastDesktopChange = -TimeInterval.infinity
    private var timeSinceSettle: TimeInterval = 0
    private var timeToNextPenguin: TimeInterval = 3
    /// The last time something moved that we have to draw.
    private var lastActivity: TimeInterval = 0

    private let snowPerFlake = 4.0
    private let maxPileHeight = 24.0
    private let settleInterval = 0.2

    /// Snow breaks off in chunks this many columns wide.
    private let chunkColumns = 4
    /// With this many chunks in the air, new ones get bigger instead of more numerous.
    private let manyChunks = 300
    /// Slower windows keep their snow. Points per second.
    private let calmWindowSpeed = 250.0
    /// How long to wait for the news that the desktop has changed.
    private let hangingTime = 0.3
    /// Piles need a moment to settle before the picture stops changing.
    private let restDelay = 5.0

    /// More snow looks better but costs battery.
    var snowfall = Snowfall.normal {
        didSet { addMissingSnowflakes() }
    }

    var wantsPenguins = true {
        didSet {
            guard !wantsPenguins else { return }
            penguins = []
            penguinSurfaces = [:]
        }
    }

    /// Penguins don't fit on anything narrower.
    private let minWalkWidth = 60.0

    /// True when nothing moves, so there is no need to draw new frames.
    var isAtRest: Bool {
        !isMoving && time - lastActivity > restDelay
    }

    private var isMoving: Bool {
        !snowflakes.isEmpty || !looseSnow.isEmpty || !hangingPiles.isEmpty
            || !snowballs.isEmpty || heldSnowball != nil || wantsPenguins
    }

    // MARK: - News from the system

    /// Called when the screen size is known or has changed.
    func resize(to newSize: CGSize) {
        guard newSize != size else { return }
        size = newSize
        // Start with flakes all over the screen instead of one long wave from the top.
        snowflakes = (0..<snowfall.snowflakeCount).map { _ in
            .random(in: size, y: .random(in: 0...max(size.height, 1)))
        }
        updateSurfaces(elapsed: 0)
    }

    /// Called when a fresh list of windows arrives (less often than every frame).
    /// `elapsed` is the time since the previous check.
    func windowsDidChange(_ newWindows: [WindowInfo], elapsed: TimeInterval) {
        windows = newWindows
        updateSurfaces(elapsed: elapsed)
    }

    /// Nil if the Dock is hidden or not at the bottom of the screen.
    func dockDidChange(_ newFrame: CGRect?) {
        guard newFrame != dockFrame else { return }
        dockFrame = newFrame
        updateSurfaces(elapsed: 0)
    }

    /// The user has switched to another desktop, so missing windows are not closed.
    func desktopDidChange() {
        lastDesktopChange = time
        awayPiles.merge(hangingPiles) { _, new in new }
        hangingPiles = [:]
        surfacesVersion += 1
    }

    // MARK: - Wishes of the user

    /// Sends all the snow that lies around off the screen.
    func clearSnow() {
        for surface in surfaces {
            guard let pile = piles[surface.id] else { continue }
            drop(pile, from: surface, canLand: false)
            piles[surface.id] = SnowPile(width: surface.columnCount)
        }
        for hanging in hangingPiles.values {
            drop(hanging.pile, from: hanging.surface, canLand: false)
        }
        hangingPiles = [:]
        awayPiles = [:]
        surfacesVersion += 1
    }

    /// True if there is enough snow here to grab it with the mouse.
    func hasSnow(at point: CGPoint) -> Bool {
        surfaces.contains { surface in
            guard let column = surface.column(at: point.x),
                  let heights = piles[surface.id]?.heights,
                  heights.indices.contains(column),
                  heights[column] >= 4
            else { return false }
            // Not right at the edge, or the user could not resize the window anymore.
            return point.y > surface.frame.maxY + 2 && point.y < surface.frame.maxY + heights[column] + 4
        }
    }

    func grabSnow(at point: CGPoint) {
        guard hasSnow(at: point) else { return }
        cursor = point
        heldSnowball = Snowball(position: point)
    }

    /// Only remembers the place. The ball gets there in the next frame.
    func dragSnowball(to point: CGPoint) {
        cursor = point
    }

    func throwSnowball() {
        guard var ball = heldSnowball else { return }
        ball.release()
        snowballs.append(ball)
        heldSnowball = nil
    }

    /// New flakes start above the screen, so that heavier snow arrives gradually.
    private func addMissingSnowflakes() {
        guard size != .zero else { return }
        while snowflakes.count < snowfall.snowflakeCount {
            snowflakes.append(.random(in: size, y: size.height * .random(in: 1...2)))
        }
    }

    // MARK: - Every frame

    func update(deltaTime: TimeInterval) {
        // After sleep or a hiccup the step could be huge, and flakes would jump.
        let deltaTime = min(deltaTime, 0.1)
        time += deltaTime
        if isMoving {
            lastActivity = time
        }

        dropHangingPiles(deltaTime: deltaTime)
        moveSnowflakes(deltaTime: deltaTime)
        moveLooseSnow(deltaTime: deltaTime)
        moveSnowballs(deltaTime: deltaTime)
        settlePiles(deltaTime: deltaTime)

        addPenguinIfNeeded(deltaTime: deltaTime)
        movePenguins(deltaTime: deltaTime)
    }

    private func dropHangingPiles(deltaTime: TimeInterval) {
        for (id, var hanging) in hangingPiles {
            hanging.age += deltaTime
            if hanging.age < hangingTime {
                hangingPiles[id] = hanging
            } else {
                hangingPiles[id] = nil
                drop(hanging.pile, from: hanging.surface)
                surfacesVersion += 1
            }
        }
    }

    private func moveSnowflakes(deltaTime: TimeInterval) {
        // Backwards, because removing a flake moves the last one into its place.
        for index in snowflakes.indices.reversed() {
            let oldY = snowflakes[index].position.y
            snowflakes[index].move(deltaTime: deltaTime)
            let position = snowflakes[index].position

            if snowflakes[index].canLand, let hit = landing(at: position, oldY: oldY) {
                if let height = piles[hit.surface.id]?.heights[hit.column], height < maxPileHeight {
                    piles[hit.surface.id]?.add(snowPerFlake, at: hit.column)
                    pilesVersion += 1
                }
                replaceSnowflake(at: index)
            } else if position.y < 0 {
                replaceSnowflake(at: index)
            }
        }
    }

    /// Starts the flake again from the top, or removes it if it should snow less now.
    private func replaceSnowflake(at index: Int) {
        if snowflakes.count > snowfall.snowflakeCount {
            snowflakes.swapAt(index, snowflakes.count - 1)
            snowflakes.removeLast()
        } else {
            snowflakes[index] = .random(in: size, y: size.height + 4)
        }
    }

    private func moveLooseSnow(deltaTime: TimeInterval) {
        var stillFalling: [LooseSnow] = []
        for var chunk in looseSnow {
            let oldY = chunk.position.y
            chunk.move(deltaTime: deltaTime)
            chunk.position.x = clampToScreen(chunk.position.x)

            if !chunk.canLand {
                if chunk.position.y > -20 { stillFalling.append(chunk) }
            } else if let hit = landing(at: chunk.position, oldY: oldY) {
                spread(chunk.amount, on: hit.surface, around: hit.column)
            } else if chunk.position.y < 0, let ground = surfaces.last {
                // The ground here is covered by a window, but snow must not get lost.
                let column = Int(chunk.position.x / Surface.columnWidth)
                spread(chunk.amount, on: ground, around: column)
            } else {
                stillFalling.append(chunk)
            }
        }
        looseSnow = stillFalling
    }

    private func moveSnowballs(deltaTime: TimeInterval) {
        // Every frame, even if the cursor rests. Then the speed drops to zero and the throw is weak.
        if var ball = heldSnowball {
            let snow = collectSnow(from: ball.position, to: cursor, radius: ball.radius)
            ball.roll(to: cursor, collecting: snow, deltaTime: deltaTime)
            heldSnowball = ball
        }

        for index in snowballs.indices {
            snowballs[index].update(deltaTime: deltaTime)
        }
        snowballs.removeAll { $0.isGone(from: size) || hitPenguin(with: $0) }
    }

    /// Takes the snow that the ball touches on its way and returns how much it was.
    private func collectSnow(from start: CGPoint, to end: CGPoint, radius: Double) -> Double {
        // A fast cursor jumps far between two frames, so we walk the way in small steps.
        let distance = hypot(end.x - start.x, end.y - start.y)
        let steps = max(Int(distance / Surface.columnWidth), 1)
        var collected = 0.0

        for step in 0...steps {
            let progress = Double(step) / Double(steps)
            let x = start.x + (end.x - start.x) * progress
            let y = start.y + (end.y - start.y) * progress

            for surface in surfaces where y + radius >= surface.frame.maxY {
                for offset in stride(from: -radius, through: radius, by: Surface.columnWidth) {
                    guard let column = surface.column(at: x + offset),
                          let heights = piles[surface.id]?.heights,
                          heights.indices.contains(column),
                          heights[column] > 0,
                          y - radius <= surface.frame.maxY + heights[column]
                    else { continue }
                    collected += piles[surface.id]?.remove(from: column..<column + 1) ?? 0
                }
            }
        }
        if collected > 0 {
            // The hole must follow the cursor at once.
            surfacesVersion += 1
        }
        return collected
    }

    private func settlePiles(deltaTime: TimeInterval) {
        timeSinceSettle += deltaTime
        guard timeSinceSettle >= settleInterval else { return }
        timeSinceSettle = 0

        for id in piles.keys {
            piles[id]?.settle()
            // Fallen snow can make a pile too high. It melts slowly, about 1 point per second.
            piles[id]?.melt(above: maxPileHeight, by: 0.2)
        }
        pilesVersion += 1
    }

    // MARK: - Penguins

    /// They come out one after another until the whole gang is here.
    private func addPenguinIfNeeded(deltaTime: TimeInterval) {
        guard wantsPenguins, let kind = Penguin.Kind.allCases.first(where: { kind in
            !penguins.contains { $0.kind == kind }
        }) else { return }

        timeToNextPenguin -= deltaTime
        guard timeToNextPenguin <= 0 else { return }

        // Not on the ground: there are more interesting places as long as there are windows.
        let places = surfaces.filter { $0.id != .ground }.shuffled() + surfaces.filter { $0.id == .ground }
        for surface in places {
            let x = Double.random(in: surface.frame.minX...surface.frame.maxX)
            guard let footing = footing(on: surface, at: x) else { continue }

            let margin = kind.size.width / 2
            let position = CGPoint(x: min(max(x, footing.minX + margin), footing.maxX - margin), y: footing.y)
            let penguin = Penguin(id: penguins.count, kind: kind, position: position)
            penguins.append(penguin)
            penguinSurfaces[penguin.id] = surface.id
            timeToNextPenguin = .random(in: 3...8)
            return
        }
    }

    private func movePenguins(deltaTime: TimeInterval) {
        for index in penguins.indices {
            let id = penguins[index].id
            let oldY = penguins[index].position.y
            penguins[index].update(deltaTime: deltaTime, footing: footing(for: penguins[index]))

            guard penguins[index].state == .falling else { continue }
            penguinSurfaces[id] = nil

            let x = penguins[index].position.x
            penguins[index].shift(by: clampToScreen(x) - x)

            let position = penguins[index].position
            if let hit = landing(at: position, oldY: oldY) {
                land(index, on: hit.surface, column: hit.column)
            } else if position.y < 0, let ground = surfaces.last {
                land(index, on: ground, column: Int(position.x / Surface.columnWidth))
            }
        }
    }

    private func land(_ index: Int, on surface: Surface, column: Int) {
        let heights = piles[surface.id]?.heights ?? []
        let height = heights.indices.contains(column) ? heights[column] : 0
        penguins[index].land(at: surface.frame.maxY + height)
        penguinSurfaces[penguins[index].id] = surface.id
    }

    private func footing(for penguin: Penguin) -> Footing? {
        guard let surfaceID = penguinSurfaces[penguin.id] else { return nil }
        // Until we know if the window is really gone, the penguin waits together with the snow.
        guard let surface = surfaces.first(where: { $0.id == surfaceID }) ?? hangingPiles[surfaceID]?.surface
        else { return nil }
        return footing(on: surface, at: penguin.position.x)
    }

    /// Nil if this place is covered by another window or too narrow to walk.
    private func footing(on surface: Surface, at x: Double) -> Footing? {
        guard let column = surface.column(at: x) else { return nil }
        let visible = surface.visibleColumns
        // From the last covered column on the left to the first one on the right.
        let first = visible[..<column].lastIndex(of: false).map { $0 + 1 } ?? 0
        let end = visible[column...].firstIndex(of: false) ?? visible.count
        // A window can stick out of the screen.
        let minX = max(surface.frame.minX + Double(first) * Surface.columnWidth, 0)
        let maxX = min(surface.frame.minX + Double(end) * Surface.columnWidth, size.width)
        guard maxX - minX >= minWalkWidth else { return nil }

        // The average of a few columns, so that the penguin doesn't shake on bumpy snow.
        let heights = piles[surface.id]?.heights ?? hangingPiles[surface.id]?.pile.heights ?? []
        let feet = heights[max(column - 2, 0)..<min(column + 3, heights.count)]
        let height = feet.isEmpty ? 0 : feet.reduce(0, +) / Double(feet.count)
        return Footing(y: surface.frame.maxY + height, minX: minX, maxX: maxX)
    }

    private func carryPenguins(on surfaceID: Surface.ID, by dx: Double) {
        guard dx != 0 else { return }
        for index in penguins.indices where penguinSurfaces[penguins[index].id] == surfaceID {
            penguins[index].shift(by: dx)
        }
    }

    /// The ball breaks on the first penguin it touches, and its snow buries the poor thing.
    private func hitPenguin(with ball: Snowball) -> Bool {
        guard let index = penguins.firstIndex(where: { $0.state == .walking && ball.hits($0.frame) })
        else { return false }

        penguins[index].getHit(by: ball)
        penguinSurfaces[penguins[index].id] = nil

        let chunkCount = 8
        for _ in 0..<chunkCount {
            looseSnow.append(LooseSnow(
                position: CGPoint(x: clampToScreen(ball.position.x), y: ball.position.y),
                velocity: CGVector(
                    dx: ball.velocity.dx * 0.2 + .random(in: -120...120),
                    dy: .random(in: 50...250)
                ),
                amount: ball.amount / Double(chunkCount)
            ))
        }
        return true
    }

    // MARK: - Surfaces

    /// Keeps exactly one pile for every surface, and no snow disappears on the way.
    private func updateSurfaces(elapsed: TimeInterval) {
        let oldSurfaces = Dictionary(uniqueKeysWithValues: surfaces.map { ($0.id, $0) })
        surfaces = makeSurfaces()

        let ids = Set(surfaces.map(\.id))
        for (id, old) in oldSurfaces where !ids.contains(id) {
            guard let pile = piles.removeValue(forKey: id) else { continue }
            surfaceDidDisappear(old, pile: pile)
        }

        for surface in surfaces {
            if let pile = piles[surface.id], let old = oldSurfaces[surface.id] {
                if old.columnCount != surface.columnCount {
                    piles[surface.id] = fit(pile, from: old, to: surface)
                } else {
                    shakeOff(from: old, to: surface, elapsed: elapsed)
                    carryPenguins(on: surface.id, by: surface.frame.minX - old.frame.minX)
                }
            } else if let known = hangingPiles.removeValue(forKey: surface.id)
                        ?? awayPiles.removeValue(forKey: surface.id) {
                piles[surface.id] = known.surface.columnCount == surface.columnCount
                    ? known.pile
                    : fit(known.pile, from: known.surface, to: surface)
            } else {
                piles[surface.id] = SnowPile(width: surface.columnCount)
            }
        }
        surfacesVersion += 1
        lastActivity = time
    }

    private func makeSurfaces() -> [Surface] {
        guard size != .zero else { return [] }

        // The Dock is always in front of windows.
        var frames: [(id: Surface.ID, frame: CGRect)] = []
        if let dockFrame {
            frames.append((.dock, dockFrame))
        }
        frames += windows.map { (.window($0.id), $0.frame) }
        frames.append((.ground, CGRect(x: 0, y: -10, width: size.width, height: 10)))

        return frames.indices.map { index in
            Surface(
                id: frames[index].id,
                frame: frames[index].frame,
                framesInFront: frames[..<index].map(\.frame)
            )
        }
    }

    private func surfaceDidDisappear(_ surface: Surface, pile: SnowPile) {
        guard case .window = surface.id else {
            drop(pile, from: surface)
            return
        }
        let hanging = HangingPile(surface: surface, pile: pile)
        if time - lastDesktopChange < 1 {
            awayPiles[surface.id] = hanging
        } else {
            hangingPiles[surface.id] = hanging
        }
    }

    // MARK: - Breaking piles apart

    /// All the snow of the pile falls.
    private func drop(_ pile: SnowPile, from surface: Surface, canLand: Bool = true) {
        var pile = pile
        for columns in chunks(of: pile) {
            // A small hop makes the pile crumble instead of falling as one plank.
            let velocity = CGVector(dx: .random(in: -40...40), dy: .random(in: 40...160))
            breakOff(columns, of: &pile, on: surface, velocity: velocity, canLand: canLand)
        }
    }

    /// The faster the window moves, the more snow stays behind.
    private func shakeOff(from old: Surface, to new: Surface, elapsed: TimeInterval) {
        let dx = new.frame.minX - old.frame.minX
        let dy = new.frame.maxY - old.frame.maxY
        let distance = hypot(dx, dy)
        guard distance > 0, var pile = piles[new.id] else { return }

        let speed = distance / max(elapsed, 1.0 / 60)
        guard speed > calmWindowSpeed else { return }

        let chance = min(distance / 500 * min(speed / 1000, 2), 0.9)
        // Snow follows the window a little, but not faster than it could be thrown.
        let push = min(speed, 600) * 0.3 / distance

        for columns in chunks(of: pile) where Double.random(in: 0..<1) < chance {
            let velocity = CGVector(
                dx: dx * push + .random(in: -30...30),
                dy: max(dy * push, 0) + .random(in: 0...60)
            )
            breakOff(columns, of: &pile, on: old, velocity: velocity)
        }
        piles[new.id] = pile
    }

    /// The surface has a new width. Snow stays where it was on the screen,
    /// and what is now outside of the surface falls.
    private func fit(_ pile: SnowPile, from old: Surface, to new: Surface) -> SnowPile {
        let shift = Int(((old.frame.minX - new.frame.minX) / Surface.columnWidth).rounded())
        var pile = pile
        var result = SnowPile(width: new.columnCount)

        for (column, height) in pile.heights.enumerated() {
            let newColumn = column + shift
            if (0..<new.columnCount).contains(newColumn) {
                result.add(height, at: newColumn)
                _ = pile.remove(from: column..<column + 1)
            }
        }
        drop(pile, from: old)
        return result
    }

    private func chunks(of pile: SnowPile) -> [Range<Int>] {
        let width = looseSnow.count < manyChunks ? chunkColumns : chunkColumns * 4
        return stride(from: 0, to: pile.heights.count, by: width).map { start in
            start..<min(start + width, pile.heights.count)
        }
    }

    private func breakOff(
        _ columns: Range<Int>,
        of pile: inout SnowPile,
        on surface: Surface,
        velocity: CGVector,
        canLand: Bool = true
    ) {
        let amount = pile.remove(from: columns)
        guard amount > 0 else { return }

        let middle = Double(columns.lowerBound + columns.upperBound) / 2
        looseSnow.append(LooseSnow(
            position: CGPoint(
                x: clampToScreen(surface.frame.minX + middle * Surface.columnWidth),
                y: surface.frame.maxY + amount / Double(columns.count)
            ),
            velocity: velocity,
            amount: amount,
            canLand: canLand
        ))
    }

    // MARK: - Landing

    /// The surface whose snow was crossed on the way down from `oldY`.
    private func landing(at position: CGPoint, oldY: Double) -> (surface: Surface, column: Int)? {
        for surface in surfaces {
            guard let column = surface.column(at: position.x),
                  let heights = piles[surface.id]?.heights,
                  heights.indices.contains(column)
            else { continue }

            let top = surface.frame.maxY + heights[column]
            if oldY >= top, position.y < top {
                return (surface, column)
            }
        }
        return nil
    }

    /// Splits the snow between a few columns, so that it doesn't land as a spike.
    private func spread(_ amount: Double, on surface: Surface, around column: Int) {
        let lastColumn = surface.columnCount - 1
        guard lastColumn >= 0 else { return }

        for offset in 0..<chunkColumns {
            let target = min(max(column - 1 + offset, 0), lastColumn)
            piles[surface.id]?.add(amount / Double(chunkColumns), at: target)
        }
        pilesVersion += 1
    }

    private func clampToScreen(_ x: Double) -> Double {
        min(max(x, 0), max(size.width - Surface.columnWidth, 0))
    }
}
