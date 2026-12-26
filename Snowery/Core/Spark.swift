import CoreGraphics
import Foundation

/// One glowing piece of a firework.
struct Spark {
    private(set) var position: CGPoint
    /// Points per second. Y points up, so falling is negative.
    private(set) var velocity: CGVector
    private(set) var age: TimeInterval = 0

    /// How long a spark glows.
    static let lifetime: TimeInterval = 1.6
    /// Sparks are light, so they fall much slower than snowballs.
    private static let gravity = 90.0

    init(position: CGPoint, velocity: CGVector) {
        self.position = position
        self.velocity = velocity
    }

    /// Called every frame.
    mutating func update(deltaTime: TimeInterval) {
        velocity.dy -= Self.gravity * deltaTime

        position.x += velocity.dx * deltaTime
        position.y += velocity.dy * deltaTime

        age += deltaTime
    }
    
    /// True if the spark has burned out.
    var isGone: Bool {
        age >= Self.lifetime
    }

    /// 1 is fully visible, 0 is invisible.
    var opacity: Double {
        let halfTime = Self.lifetime / 2
        let timeLeft = Self.lifetime - age

        return min(max(timeLeft / halfTime, 0), 1)
    }

    /// The explosion: `count` sparks that start at one point and fly apart in a circle.
    static func ring(at center: CGPoint, count: Int, speed: Double) -> [Spark] {
        guard count > 0 else { return [] }

        var sparks: [Spark] = []

        for i in 0..<count {
            let angle = 2 * Double.pi * Double(i) / Double(count)

            let velocity = CGVector(
                dx: cos(angle) * speed,
                dy: sin(angle) * speed
            )

            sparks.append(Spark(position: center, velocity: velocity))
        }

        return sparks
    }
}
