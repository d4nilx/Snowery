import CoreGraphics
import Foundation

/// The place where a penguin stands and how far it can walk there.
struct Footing {
    /// The height of the snow under the feet.
    let y: Double
    let minX: Double
    let maxX: Double
}

struct Penguin: Identifiable {
    enum Kind: CaseIterable {
        case foreman, sleeper, prankster, skater, kid

        /// Points per second.
        var speed: Double {
            switch self {
            case .foreman: 30
            case .sleeper: 12
            case .prankster: 40
            case .skater: 90
            case .kid: 55
            }
        }

        var size: CGSize {
            switch self {
            case .foreman, .sleeper, .prankster: CGSize(width: 32, height: 40)
            case .skater: CGSize(width: 32, height: 42)
            case .kid: CGSize(width: 24, height: 28)
            }
        }

        /// How long it walks around before it sits down, on average.
        var walkTime: TimeInterval {
            self == .sleeper ? 8 : 20
        }

        var sitTime: ClosedRange<TimeInterval> {
            self == .sleeper ? 30...60 : 5...15
        }
    }

    /// A case can carry data. In C# you would need a class for that.
    enum State: Equatable {
        case walking
        case sitting(timeLeft: TimeInterval)
        case falling
        /// Flat on the ground after a fall.
        case lying(timeLeft: TimeInterval)
        case climbing(to: CGPoint)
        /// Walks from end to end and clears the snow. Done when there are no turns left.
        case shoveling(turnsLeft: Int)
        /// Runs away from the cursor.
        case fleeing(timeLeft: TimeInterval)
        /// About to throw a snowball.
        case aiming(timeLeft: TimeInterval)
        /// On the way to a place on the same surface.
        case going(to: Double, speed: Double)
    }

    let id: Int
    let kind: Kind
    /// The point between the feet.
    private(set) var position: CGPoint
    private(set) var velocity = CGVector.zero
    /// 1 is right, -1 is left.
    private(set) var direction = 1.0
    private(set) var state = State.walking

    private static let gravity = 900.0
    private static let climbSpeed = 120.0
    private static let shovelSpeed = 60.0

    init(id: Int, kind: Kind, position: CGPoint) {
        self.id = id
        self.kind = kind
        self.position = position
    }

    /// The rectangle around the penguin, for `Snowball.hits`.
    var frame: CGRect {
        CGRect(
            x: position.x - kind.size.width / 2,
            y: position.y,
            width: kind.size.width,
            height: kind.size.height
        )
    }

    /// A penguin that is already down is left alone.
    var canBeHit: Bool {
        switch state {
        case .falling, .lying: false
        case .walking, .sitting, .climbing, .shoveling, .fleeing, .aiming, .going: true
        }
    }

    /// True if the cursor is too close. World asks this every frame.
    func isScared(of cursor: CGPoint) -> Bool {
        switch state {
        case .walking, .sitting:
            break
        default:
            return false
        }
        let dx = cursor.x - frame.midX
        let dy = cursor.y - frame.midY
        return hypot(dx, dy) < 80
    }

    // MARK: - Every frame

    /// `footing` is nil when there is nothing under the feet.
    mutating func update(deltaTime: TimeInterval, footing: Footing?) {
        switch (state, footing) {
        case (.falling, _):
            fall(deltaTime: deltaTime)
        case (.climbing(let target), _):
            climb(to: target, deltaTime: deltaTime)
        case (_, nil):
            state = .falling
            velocity = .zero
        case (.walking, let footing?):
            walk(speed: kind.speed, deltaTime: deltaTime, on: footing)
        case (.sitting(let timeLeft), let footing?):
            sit(timeLeft: timeLeft, deltaTime: deltaTime, on: footing)
        case (.lying(let timeLeft), let footing?):
            lie(timeLeft: timeLeft, deltaTime: deltaTime, on: footing)
        case (.shoveling(let turnsLeft), let footing?):
            shovel(turnsLeft: turnsLeft, deltaTime: deltaTime, on: footing)
        case (.fleeing(let timeLeft), let footing?):
            run(timeLeft: timeLeft, deltaTime: deltaTime, on: footing)
        case (.aiming(let timeLeft), let footing?):
            position.y = footing.y
            let remaining = timeLeft - deltaTime
            state = remaining > 0 ? .aiming(timeLeft: remaining) : .walking
        case (.going(let x, let speed), let footing?):
            go(to: x, speed: speed, deltaTime: deltaTime, on: footing)
        }
    }

    private mutating func walk(speed: Double, deltaTime: TimeInterval, on footing: Footing) {
        position.x += speed * direction * deltaTime
        position.y = footing.y

        let halfWidth = kind.size.width / 2
        let minX = footing.minX + halfWidth
        let maxX = footing.maxX - halfWidth

        guard minX <= maxX else {
            position.x = (minX + maxX) / 2
            return
        }

        if position.x < minX {
            position.x = minX
            direction = 1
        } else if position.x > maxX {
            position.x = maxX
            direction = -1
        }
    }

    private mutating func fall(deltaTime: TimeInterval) {
        velocity.dy -= Self.gravity * deltaTime
        position.x += velocity.dx * deltaTime
        position.y += velocity.dy * deltaTime
    }

    private mutating func lie(timeLeft: TimeInterval, deltaTime: TimeInterval, on footing: Footing) {
        position.y = footing.y
        let remaining = timeLeft - deltaTime
        state = remaining > 0 ? .lying(timeLeft: remaining) : .walking
    }

    private mutating func sit(timeLeft: TimeInterval, deltaTime: TimeInterval, on footing: Footing) {
        position.y = footing.y
        let remaining = timeLeft - deltaTime
        state = remaining > 0 ? .sitting(timeLeft: remaining) : .walking
    }

    private mutating func climb(to target: CGPoint, deltaTime: TimeInterval) {
        let dx = target.x - position.x
        let dy = target.y - position.y
        let distance = hypot(dx, dy)
        let step = Self.climbSpeed * deltaTime

        guard distance > step else {
            position = target
            return
        }
        position.x += dx / distance * step
        position.y += dy / distance * step
    }

    private mutating func shovel(turnsLeft: Int, deltaTime: TimeInterval, on footing: Footing) {
        let oldDirection = direction
        walk(speed: Self.shovelSpeed, deltaTime: deltaTime, on: footing)
        guard direction != oldDirection else { return }
        state = turnsLeft > 1 ? .shoveling(turnsLeft: turnsLeft - 1) : .walking
    }

    private mutating func run(timeLeft: TimeInterval, deltaTime: TimeInterval, on footing: Footing) {
        walk(speed: kind.speed * 3, deltaTime: deltaTime, on: footing)
        let remaining = timeLeft - deltaTime
        state = remaining > 0 ? .fleeing(timeLeft: remaining) : .walking
    }

    private mutating func go(to x: Double, speed: Double, deltaTime: TimeInterval, on footing: Footing) {
        position.y = footing.y
        let step = speed * deltaTime
        if abs(x - position.x) <= step {
            position.x = x
            state = .walking
        } else {
            direction = x > position.x ? 1 : -1
            position.x += direction * step
        }
    }

    // MARK: - For World

    /// Where the snowball is while the penguin aims.
    var hand: CGPoint {
        CGPoint(x: position.x + direction * 18, y: position.y + kind.size.height - 6)
    }

    mutating func aim(at x: Double) {
        direction = x > position.x ? 1 : -1
        state = .aiming(timeLeft: 0.8)
    }

    mutating func startGoing(to x: Double, speed: Double) {
        state = .going(to: x, speed: speed)
    }

    /// The cursor has scared the penguin.
    mutating func flee(from cursor: CGPoint) {
        direction = position.x > cursor.x ? 1 : -1
        state = .fleeing(timeLeft: 1.5)
    }

    /// A falling penguin has reached the snow.
    mutating func land(at y: Double) {
        position.y = y
        velocity = .zero
        state = .lying(timeLeft: 2)
    }

    /// A snowball has hit the penguin.
    mutating func getHit(by ball: Snowball) {
        state = .falling
        velocity = CGVector(
            dx: min(max(ball.velocity.dx * 0.3, -300), 300),
            dy: 250
        )
    }

    mutating func sitDown(for time: TimeInterval) {
        state = .sitting(timeLeft: time)
    }

    /// Called again on the way if the target moves.
    mutating func climb(to target: CGPoint) {
        velocity = .zero
        state = .climbing(to: target)
    }

    /// The climb is over.
    mutating func standUp() {
        state = .walking
    }

    /// Two turns are enough to visit both ends.
    mutating func startShoveling() {
        state = .shoveling(turnsLeft: 2)
    }

    /// There is no way to climb any further.
    mutating func letGo() {
        velocity = .zero
        state = .falling
    }

    /// The surface under the feet has moved, or the penguin has reached the edge of the screen.
    mutating func shift(by dx: Double) {
        position.x += dx
    }
}
