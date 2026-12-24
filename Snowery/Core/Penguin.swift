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
    }

    /// A case can carry data. In C# you would need a class for that.
    enum State: Equatable {
        case walking
        case falling
        /// Flat on the ground after a fall.
        case lying(timeLeft: TimeInterval)
    }

    let id: Int
    let kind: Kind
    /// The point between the feet.
    private(set) var position: CGPoint
    private(set) var velocity = CGVector.zero
    /// 1 is right, -1 is left.
    private(set) var direction = 1.0
    private(set) var state = State.walking

    init(id: Int, kind: Kind, position: CGPoint) {
        self.id = id
        self.kind = kind
        self.position = position
    }

    /// The rectangle around the penguin, for `Snowball.hits`.
    var frame: CGRect {
        // TODO: 1. position is the middle of the bottom edge, and the size is in kind.size.
        //   Return CGRect(x:y:width:height:). Which x does the left edge have?
        //   Example: position (100, 50), size 32 x 40 -> x 84, y 50, width 32, height 40
        return .null
    }

    /// Called every frame. `footing` is nil when there is nothing under the feet.
    mutating func update(deltaTime: TimeInterval, footing: Footing?) {
        // TODO: 2. Decide what to do. The methods below do the work.
        //   - If the penguin is falling: call fall. It doesn't matter if there is footing.
        //   - If there is no footing: switch the state to falling and set velocity to zero.
        //   - If it is walking: call walk. If it is lying: call lie.
        //   Hint: switch over state. `case .lying(let timeLeft):` takes the data out of the case.
        //   Hint: guard let footing else { ... return } is the check for nil.
    }

    private mutating func walk(deltaTime: TimeInterval, on footing: Footing) {
        // TODO: 3.1. Move position.x by kind.speed in the current direction.
        //   direction is 1 or -1, so you can simply multiply.

        // TODO: 3.2. Stand on the snow: position.y is footing.y.

        // TODO: 3.3. Turn around at the ends. The whole penguin must stay between minX and maxX,
        //   so its middle can only be half a width away from them.
        //   Too far left: put it at the limit and set direction to 1. Too far right: the opposite.
    }

    private mutating func fall(deltaTime: TimeInterval) {
        // TODO: 4. The same as Snowball.update: gravity 900 changes velocity.dy,
        //   velocity changes position. The state doesn't change here, see land.
    }

    private mutating func lie(timeLeft: TimeInterval, deltaTime: TimeInterval, on footing: Footing) {
        // TODO: 5. Stay on the snow (position.y again) and count down.
        //   If time is left, the state is lying with the new time. If not, it is walking.
        //   Example: timeLeft 0.5, deltaTime 0.1 -> .lying(timeLeft: 0.4)
    }

    /// World calls it when a falling penguin has reached the snow.
    mutating func land(at y: Double) {
        // TODO: 6. Put position.y at y, set velocity to zero and lie down for 2 seconds.
    }

    /// World calls it when a snowball has hit the penguin.
    mutating func getHit(by ball: Snowball) {
        // TODO: 7. Knock it into the air: the state is falling, and the velocity is
        //   dx: 0.3 of the ball's speed, but between -300 and 300,
        //   dy: 250, so that it hops up first.
        //   Hint: min(max(value, low), high), as in Snowball.hits.
    }

    // MARK: - For World

    /// The window under the feet has moved, or the penguin has reached the edge of the screen.
    mutating func shift(by dx: Double) {
        position.x += dx
    }
}
