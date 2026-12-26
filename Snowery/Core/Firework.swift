import CoreGraphics
import Foundation

/// A rocket that flies up and bursts into sparks.
struct Firework {
    /// Which colors to use. Rendering knows what they look like.
    let colorIndex: Int
    /// Nil after the explosion.
    private(set) var rocket: CGPoint?
    private(set) var sparks: [Spark] = []

    private let burstHeight: Double
    /// Rockets of one salvo start one after another.
    private var delay: TimeInterval

    private static let rocketSpeed = 320.0

    init(start: CGPoint, burstHeight: Double, delay: TimeInterval, colorIndex: Int) {
        rocket = start
        self.burstHeight = burstHeight
        self.delay = delay
        self.colorIndex = colorIndex
    }

    var isWaiting: Bool { delay > 0 }

    var isGone: Bool { rocket == nil && sparks.isEmpty }

    mutating func update(deltaTime: TimeInterval) {
        if delay > 0 {
            delay -= deltaTime
            return
        }

        if var position = rocket {
            position.y += Self.rocketSpeed * deltaTime
            rocket = position
            if position.y >= burstHeight {
                explode(at: position)
            }
            return
        }

        for index in sparks.indices {
            sparks[index].update(deltaTime: deltaTime)
        }
        sparks.removeAll { $0.isGone }
    }

    private mutating func explode(at center: CGPoint) {
        rocket = nil
        sparks = Spark.ring(at: center, count: 16, speed: 90)
            + Spark.ring(at: center, count: 10, speed: 55)
            + Spark.ring(at: center, count: 6, speed: 25)
    }
}
