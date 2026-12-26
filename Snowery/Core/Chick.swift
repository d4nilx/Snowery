import CoreGraphics
import Foundation

/// A baby penguin that hops around the Christmas tree and naps between the games.
struct Chick {
    enum State {
        case hopping, standing, napping
    }

    /// The point between the feet.
    private(set) var position: CGPoint
    /// 1 is right, -1 is left.
    private(set) var direction: Double
    private(set) var state = State.standing

    /// How far through the current hop, from 0 to 1.
    private var hopProgress = 0.0
    private var hopsLeft = 0
    private var restLeft: TimeInterval

    static let width = 20.0
    private static let hopDuration = 0.4
    private static let hopLength = 10.0
    private static let hopHeight = 10.0

    init(position: CGPoint) {
        self.position = position
        direction = Bool.random() ? 1 : -1
        restLeft = .random(in: 0.5...3)
    }

    /// `playground` is where it may hop, and `groundY` is the height of the snow under a place.
    mutating func update(deltaTime: TimeInterval, playground: ClosedRange<Double>, groundY: (Double) -> Double) {
        if state == .hopping {
            hop(deltaTime: deltaTime)
        } else {
            rest(deltaTime: deltaTime)
        }

        if position.x < playground.lowerBound {
            position.x = playground.lowerBound
            direction = 1
        } else if position.x > playground.upperBound {
            position.x = playground.upperBound
            direction = -1
        }
        position.y = groundY(position.x) + sin(hopProgress * .pi) * Self.hopHeight
    }

    private mutating func hop(deltaTime: TimeInterval) {
        position.x += direction * Self.hopLength * deltaTime / Self.hopDuration
        hopProgress += deltaTime / Self.hopDuration
        guard hopProgress >= 1 else { return }

        hopProgress = 0
        hopsLeft -= 1
        if hopsLeft <= 0 {
            // Every fourth break is a nap.
            state = Int.random(in: 0..<4) == 0 ? .napping : .standing
            restLeft = state == .napping ? .random(in: 8...20) : .random(in: 1...4)
        }
    }

    private mutating func rest(deltaTime: TimeInterval) {
        restLeft -= deltaTime
        guard restLeft <= 0 else { return }

        state = .hopping
        hopsLeft = .random(in: 2...8)
        if Bool.random() { direction = -direction }
    }
}
