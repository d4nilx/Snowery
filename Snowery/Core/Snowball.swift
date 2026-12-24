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

    init(position: CGPoint) {
        self.position = position
    }

    /// More snow makes a bigger ball.
    var radius: Double {
        // TODO: 1. Return 4 plus the square root of amount, but no more than 24.
        //   Hint: amount.squareRoot() and min(a, b).
        //   Example: amount 0 -> 4, amount 100 -> 14, amount 10000 -> 24
        return 4
    }

    /// The cursor has moved, and the ball has picked up some snow on the way.
    mutating func roll(to newPosition: CGPoint, collecting snow: Double, deltaTime: TimeInterval) {
        // TODO: 2.1. If deltaTime is not greater than 0, leave. We must not divide by zero.

        // TODO: 2.2. Remember how fast the ball moves, we need it for the throw:
        //   velocity = (new position - old position) / deltaTime, separately for dx and dy.
        //   Example: from (0, 0) to (10, 5) in 0.1 s -> velocity (100, 50)

        // TODO: 2.3. Move the ball to newPosition and add the snow to amount.
        //   Think about the order: what happens to 2.2 if you move the ball first?
    }

    /// The user let go of the mouse button.
    mutating func release() {
        // TODO: 3. Switch the state to flying. One line.
    }

    /// Called every frame.
    mutating func update(deltaTime: TimeInterval) {
        // TODO: 4.1. Only a flying ball moves by itself. Leave if it is held.

        // TODO: 4.2. Pull velocity.dy down by gravity (900 points per second, every second),
        //   then move the position by velocity. Like in Godot:
        //   velocity.y += gravity * delta, position += velocity * delta.
        //   LooseSnow.move does almost the same, but the ball needs no air drag.
    }

    /// True if the ball touches this rectangle. We need it for penguins.
    func hits(_ frame: CGRect) -> Bool {
        // TODO: 5. Find the point of the rectangle that is closest to the center of the ball:
        //   closestX is position.x limited to frame.minX...frame.maxX, the same for Y.
        //   Hint: min(max(value, low), high) is Math.Clamp in C#.
        //   If the distance to that point is not greater than radius, it is a hit.
        //   Hint: hypot(dx, dy) is the length of a vector.
        return false
    }

    /// True if the ball has left the screen and can be removed.
    func isGone(from screen: CGSize) -> Bool {
        // TODO: 6. The whole ball is past the left, right or bottom edge.
        //   The top doesn't count: from there the ball comes back.
        return false
    }
}
