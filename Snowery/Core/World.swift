import Foundation

/// Увесь стан гри. Не знає про AppKit і SpriteKit.
final class World {
    private(set) var windows: [WindowInfo] = []
    private(set) var piles: [WindowInfo.ID: SnowPile] = [:]
    private(set) var penguins: [Penguin] = []

    /// Викликаємо, коли прийшов свіжий список вікон (рідше, ніж кожен кадр).
    func windowsDidChange(_ newWindows: [WindowInfo]) {
        windows = newWindows
        // TODO: крок 4 - створити кучугури для нових вікон, прибрати для закритих
    }

    /// Викликаємо кожен кадр.
    func update(deltaTime: TimeInterval) {
        // TODO: крок 4 - рухати сніг
        for index in penguins.indices {
            penguins[index].update(deltaTime: deltaTime, windows: windows)
        }
    }
}
