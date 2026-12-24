import CoreGraphics
import Foundation

/// The whole state of the game. Knows nothing about AppKit or SpriteKit.
final class World {
    private(set) var windows: [WindowInfo] = []
    private(set) var edges: [WindowEdge] = []
    private(set) var piles: [WindowInfo.ID: SnowPile] = [:]
    private(set) var snowflakes: [Snowflake] = []
    private(set) var penguins: [Penguin] = []

    /// Goes up when the piles look different, so that we only redraw them when needed.
    private(set) var pilesVersion = 0

    private var size = CGSize.zero
    private var timeSinceSettle = 0.0

    /// More flakes look better but cost battery.
    private let snowflakeCount = 150
    private let snowPerFlake = 4.0
    private let maxPileHeight = 24.0
    private let settleInterval = 0.2

    /// Called when the screen size is known or has changed.
    func resize(to newSize: CGSize) {
        guard newSize != size else { return }
        size = newSize
        // Start with flakes all over the screen instead of one long wave from the top.
        snowflakes = (0..<snowflakeCount).map { _ in
            .random(in: size, y: .random(in: 0...max(size.height, 1)))
        }
    }

    /// Called when a fresh list of windows arrives (less often than every frame).
    func windowsDidChange(_ newWindows: [WindowInfo]) {
        windows = newWindows
        edges = newWindows.indices.map { WindowEdge(window: newWindows[$0], windowsInFront: newWindows[..<$0]) }
        updatePiles()
        pilesVersion += 1
    }

    /// Keeps exactly one pile for every open window.
    private func updatePiles() {
        let ids = Set(windows.map(\.id))

        piles = piles.filter { ids.contains($0.key) }

        for window in windows {
            let count = WindowEdge.columnCount(for: window)

            if piles[window.id]?.heights.count != count {
                piles[window.id] = SnowPile(width: count)
            }
        }
    }

    /// Called every frame.
    func update(deltaTime: TimeInterval) {
        // After sleep or a hiccup the step could be huge, and flakes would jump.
        let deltaTime = min(deltaTime, 0.1)

        moveSnowflakes(deltaTime: deltaTime)
        settlePiles(deltaTime: deltaTime)

        for index in penguins.indices {
            penguins[index].update(deltaTime: deltaTime, windows: windows)
        }
    }

    private func moveSnowflakes(deltaTime: TimeInterval) {
        for index in snowflakes.indices {
            let oldY = snowflakes[index].position.y
            snowflakes[index].move(deltaTime: deltaTime)

            if land(snowflakes[index], oldY: oldY) || snowflakes[index].position.y < 0 {
                snowflakes[index] = .random(in: size, y: size.height + 4)
            }
        }
    }

    /// Adds the flake to a pile if it has just crossed the pile's surface.
    private func land(_ flake: Snowflake, oldY: Double) -> Bool {
        guard flake.canLand else { return false }

        for edge in edges {
            guard let column = edge.column(at: flake.position.x),
                  let heights = piles[edge.windowID]?.heights,
                  heights.indices.contains(column)
            else { continue }

            let surface = edge.frame.maxY + heights[column]
            guard oldY >= surface, flake.position.y < surface else { continue }

            if heights[column] < maxPileHeight {
                piles[edge.windowID]?.add(snowPerFlake, at: column)
                pilesVersion += 1
            }
            return true
        }
        return false
    }

    private func settlePiles(deltaTime: TimeInterval) {
        timeSinceSettle += deltaTime
        guard timeSinceSettle >= settleInterval else { return }
        timeSinceSettle = 0

        for id in piles.keys {
            piles[id]?.settle()
        }
    }
}
