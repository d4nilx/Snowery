import Foundation

/// The whole state of the game. Knows nothing about AppKit or SpriteKit.
final class World {
    private(set) var windows: [WindowInfo] = []
    private(set) var piles: [WindowInfo.ID: SnowPile] = [:]
    private(set) var penguins: [Penguin] = []

    /// Called when a fresh list of windows arrives (less often than every frame).
    func windowsDidChange(_ newWindows: [WindowInfo]) {
        windows = newWindows
        // TODO(#6): add piles for new windows, remove them for closed ones
    }

    /// Called every frame.
    func update(deltaTime: TimeInterval) {
        // TODO(#6): move the snow
        for index in penguins.indices {
            penguins[index].update(deltaTime: deltaTime, windows: windows)
        }
    }
}
