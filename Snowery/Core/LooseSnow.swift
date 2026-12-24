import CoreGraphics
import Foundation

/// A chunk of snow that broke off a pile and is falling.
struct LooseSnow {
    var position: CGPoint
    /// Points per second. Y points up, so falling is negative.
    var velocity: CGVector
    /// How much snow it carries, in the same units as `SnowPile.totalSnow`.
    let amount: Double
    /// False for snow that is being cleared: it falls past everything and off the screen.
    var canLand = true

    private static let gravity = 600.0
    private static let maxFallSpeed = 500.0
    /// The share of sideways speed that air takes away per second.
    private static let airDrag = 1.5

    mutating func move(deltaTime: TimeInterval) {
        velocity.dy = max(velocity.dy - Self.gravity * deltaTime, -Self.maxFallSpeed)
        velocity.dx *= max(0, 1 - Self.airDrag * deltaTime)
        position.x += velocity.dx * deltaTime
        position.y += velocity.dy * deltaTime
    }
}
