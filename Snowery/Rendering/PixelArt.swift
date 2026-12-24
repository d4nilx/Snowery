import SpriteKit

/// Turns drawings made of letters into textures. Every letter is one pixel.
enum PixelArt {
    /// Letters that are not in the palette stay transparent.
    static func texture(_ rows: [String], palette: [Character: NSColor]) -> SKTexture {
        let size = CGSize(width: rows.map(\.count).max() ?? 0, height: rows.count)
        // Flipped, so that the first row is at the top.
        let image = NSImage(size: size, flipped: true) { _ in
            for (y, row) in rows.enumerated() {
                for (x, letter) in row.enumerated() {
                    guard let color = palette[letter] else { continue }
                    color.setFill()
                    CGRect(x: x, y: y, width: 1, height: 1).fill()
                }
            }
            return true
        }
        let texture = SKTexture(image: image)
        // Keeps the pixels sharp when the texture is scaled up.
        texture.filteringMode = .nearest
        return texture
    }

    static let snowball = [
        "...oooooo...",
        ".oowwwwwwoo.",
        ".owwwwwwwwo.",
        "owwwswwwwwwo",
        "owwsswwwwwwo",
        "owwwwwwwwwwo",
        "owwwwwwwswwo",
        "owwwwwwsswwo",
        "owwwwwwwwsso",
        ".owswwwwsso.",
        ".oowwwsssoo.",
        "...oooooo...",
    ]
}
