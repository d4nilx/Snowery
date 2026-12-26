import CoreGraphics
import Foundation

/// A ball that the user rolls out of the snow with the mouse and throws.
struct Snowball {
    enum State {
        /// The mouse button is down, the ball follows the cursor.
        case held
        /// The user let go, now gravity takes over.
        case flying
    }
    
    private(set) var state = State.held
    /// The center of the ball.
    private(set) var position: CGPoint
    /// Points per second. Y points up, so falling is negative.
    private(set) var velocity = CGVector.zero
    /// How much snow is in the ball.
    private(set) var amount = 0.0
    /// The penguin that threw it, or nil if it was the user.
    private(set) var thrower: Penguin.ID?
    
    init(position: CGPoint) {
        self.position = position
    }
    
    /// A ball that a penguin has just thrown.
    init(position: CGPoint, velocity: CGVector, amount: Double, thrower: Penguin.ID) {
        self.position = position
        self.velocity = velocity
        self.amount = amount
        self.thrower = thrower
        state = .flying
    }

    /// The speed a ball needs at `start` to arrive at `target` after `time` seconds.
    static func velocity(from start: CGPoint, to target: CGPoint, time: TimeInterval) -> CGVector {
        guard time > 0 else { return .zero }

        let gravity = 900.0
        // Gravity pulls the ball down on the way, so aim that much higher.
        let drop = gravity * time * time / 2
        let dx = (target.x - start.x) / time
        let dy = (target.y - start.y + drop) / time

        return CGVector(dx: dx, dy: dy)
    }

    /// More snow makes a bigger ball.
    var radius: Double {
        min(4 + amount.squareRoot(), 24)
    }

    /// The cursor has moved, and the ball has picked up some snow on the way.
    mutating func roll(to newPosition: CGPoint, collecting snow: Double, deltaTime: TimeInterval) {
        guard deltaTime > 0 else { return }

        velocity = CGVector(
            dx: (newPosition.x - position.x) / deltaTime,
            dy: (newPosition.y - position.y) / deltaTime
        )
        position = newPosition
        amount += snow
    }

    /// The user let go of the mouse button.
    mutating func release() {
        state = .flying
    }

    /// Called every frame.
    mutating func update(deltaTime: TimeInterval) {
        guard state == .flying else { return }

        velocity.dy -= 900 * deltaTime
        position.x += velocity.dx * deltaTime
        position.y += velocity.dy * deltaTime
    }

    /// True if the ball touches this rectangle. We need it for penguins.
    func hits(_ frame: CGRect) -> Bool {
        let closestX = min(max(position.x, frame.minX), frame.maxX)
        let closestY = min(max(position.y, frame.minY), frame.maxY)

        let dx = position.x - closestX
        let dy = position.y - closestY

        return hypot(dx, dy) <= radius
    }

    /// True if the ball has left the screen and can be removed.
    /// The top doesn't count: from there the ball comes back.
    func isGone(from screen: CGSize) -> Bool {
        position.x + radius < 0
            || position.x - radius > screen.width
            || position.y + radius < 0
    }
}
