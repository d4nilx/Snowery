import CoreGraphics
import Foundation

struct Snowflake {
    var position: CGPoint
    /// Points per second, downwards.
    var speed: Double
    /// Points per second, sideways.
    var drift: Double
    /// Only some flakes settle on windows. The rest fall in front of them,
    /// otherwise a maximized window would catch all the snow at the top of the screen.
    var canLand: Bool

    /// A new flake at a random place along the top of the screen.
    static func random(in size: CGSize, y: Double) -> Snowflake {
        Snowflake(
            position: CGPoint(x: .random(in: 0...max(size.width, 1)), y: y),
            speed: .random(in: 40...90),
            drift: .random(in: -10...10),
            canLand: .random(in: 0..<1) < 0.4
        )
    }

    mutating func move(deltaTime: TimeInterval) {
        position.x += drift * deltaTime
        position.y -= speed * deltaTime
    }
}
