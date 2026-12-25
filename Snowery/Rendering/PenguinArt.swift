import SpriteKit

/// The drawings of the penguins. See PixelArt for how the letters work.
///
/// k outline, b body, w belly, e eye, y and Y beak and feet, c cheek, r mouth,
/// P and p white wool, H and h hat, S and s scarf, g metal, n wood, G gold, o ice, z sleep.
enum PenguinArt {
    enum Pose: CaseIterable {
        case standing, leaningLeft, leaningRight, sitting, falling, lying
        /// What only this penguin does: shoveling, sleeping, aiming, stealing a gift.
        case special
    }

    /// How many points one pixel of a drawing takes on the screen.
    static let pixelSize = 2.0

    static func texture(for kind: Penguin.Kind, pose: Pose) -> SKTexture {
        PixelArt.texture(drawing(of: kind, pose: pose), palette: palette(for: kind))
    }

    static func drawing(of kind: Penguin.Kind, pose: Pose) -> [String] {
        let standing = standing(kind)
        return switch pose {
        case .standing: standing
        case .leaningLeft: leaning(standing, by: -1)
        case .leaningRight: leaning(standing, by: 1)
        case .sitting: sitting(kind, standing: standing)
        case .falling: kind == .kid ? kidFalling : replacing(rowsOf: standing, with: fallingRows)
        case .lying: lying(standing)
        case .special: special(kind, standing: standing)
        }
    }

    // MARK: - Poses

    /// The upper part leans to one side, and the foot on the other side goes up.
    private static func leaning(_ rows: [String], by offset: Int) -> [String] {
        var rows = rows
        for index in 0..<rows.count * 6 / 10 {
            rows[index] = shifted(rows[index], by: offset)
        }

        let feet = Array(rows[rows.count - 1])
        var ground = feet
        var above = Array(rows[rows.count - 2])
        for x in feet.indices where feet[x] != "." && (x < feet.count / 2) == (offset > 0) {
            above[x] = feet[x]
            ground[x] = "."
        }
        rows[rows.count - 2] = String(above)
        rows[rows.count - 1] = String(ground)
        return rows
    }

    /// Shorter than standing, with the feet stretched out.
    private static func sitting(_ kind: Penguin.Kind, standing: [String]) -> [String] {
        if kind == .kid {
            return standing[..<10] + standing[11..<13] + [".yyy....yyy."]
        }
        return standing[..<14] + standing[16..<19] + ["..yyyy....yyyy.."]
    }

    /// On its side, with stars around the head.
    private static func lying(_ rows: [String]) -> [String] {
        let pixels = rows.map(Array.init)
        let turned = pixels[0].indices.map { x in String(pixels.map { $0[x] }) }
        return combined(turned, stars, x: pixels.count - 5, y: 0, top: 2)
    }

    private static func special(_ kind: Penguin.Kind, standing: [String]) -> [String] {
        switch kind {
        case .foreman: combined(standing, shovel, x: 13, y: 9)
        case .sleeper: combined(sitting(kind, standing: standing), sleep, x: 13, y: 0, top: 1)
        case .prankster: combined(replacing(rowsOf: standing, with: fallingRows.filter { !(8...10).contains($0.key) }), snowball, x: 14, y: 1)
        case .skater: standing
        case .kid: combined(standing, gift, x: 10, y: 7)
        }
    }

    // MARK: - Tools

    private static func shifted(_ row: String, by offset: Int) -> String {
        offset > 0
            ? String(repeating: ".", count: offset) + row.dropLast(offset)
            : row.dropFirst(-offset) + String(repeating: ".", count: -offset)
    }

    private static func replacing(rowsOf rows: [String], with changes: [Int: String]) -> [String] {
        rows.enumerated().map { changes[$0.offset] ?? $0.element }
    }

    /// Puts `extra` over `rows`. `top` adds empty rows above them.
    private static func combined(_ rows: [String], _ extra: [String], x: Int, y: Int, top: Int = 0) -> [String] {
        let width = max(rows[0].count, x + extra[0].count)
        let height = max(rows.count + top, y + extra.count)
        var pixels = Array(repeating: Array(repeating: Character("."), count: width), count: height)

        for (drawing, left, first) in [(rows, 0, top), (extra, x, y)] {
            for (rowIndex, row) in drawing.enumerated() {
                for (column, letter) in row.enumerated() where letter != "." {
                    pixels[first + rowIndex][left + column] = letter
                }
            }
        }
        return pixels.map { String($0) }
    }

    // MARK: - Colors

    private static func palette(for kind: Penguin.Kind) -> [Character: NSColor] {
        let clothes: [Character: Int] = switch kind {
        case .foreman: ["H": 0xE2434B, "h": 0xB62F3A, "S": 0xE2434B, "s": 0xB62F3A]
        case .sleeper: ["H": 0x4C9BE8, "h": 0x3578BE, "S": 0x8CC8F5, "s": 0x5FA3DA]
        case .prankster: ["H": 0x4DB66A, "h": 0x35904F, "S": 0xF2C94C, "s": 0xCF9F2B]
        case .skater: ["H": 0x9B6BDF, "h": 0x774ABB, "S": 0x9B6BDF, "s": 0x774ABB]
        case .kid: ["H": 0xFFC93C, "h": 0xDFA11F, "S": 0xF58A3C, "s": 0xD06A22]
        }
        return commonColors.merging(clothes) { _, new in new }.mapValues { color($0) }
    }

    private static let commonColors: [Character: Int] = [
        "k": 0x1E2742, "b": 0x3B4F7D, "w": 0xF6F9FF, "e": 0x141828,
        "y": 0xF7A325, "Y": 0xD9801A, "c": 0xF9AFC0, "r": 0xB8323C,
        "P": 0xFFFFFF, "p": 0xCFDDF0, "o": 0x9EC7F0, "z": 0x7FA6DD,
        "g": 0x9FB2C8, "n": 0x9A6236, "G": 0xFFD34E,
    ]

    private static func color(_ hex: Int) -> NSColor {
        NSColor(
            red: Double(hex >> 16 & 0xFF) / 255,
            green: Double(hex >> 8 & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            alpha: 1
        )
    }

    // MARK: - Drawings

    private static func standing(_ kind: Penguin.Kind) -> [String] {
        switch kind {
        case .foreman: foreman
        case .sleeper: replacing(rowsOf: foreman, with: sleeperRows)
        case .prankster: replacing(rowsOf: foreman, with: pranksterRows)
        case .skater: replacing(rowsOf: foreman, with: skaterRows) + [".gggggg..gggggg."]
        case .kid: kid
        }
    }

    private static let foreman = [
        ".......PP.......",
        "......PPPp......",
        ".....kHHHhk.....",
        "....kHHHHHhk....",
        "...kHHHHHHHhk...",
        "...kPPPPPPPpk...",
        "...kbwwbbwwbk...",
        "..kbwwwwwwwwbk..",
        "..kbwewwwwewbk..",
        "..kbwewyywewbk..",
        "..kbcwwYYwwcbk..",
        "...kSSSSSSSsk...",
        "..kbsSSSSSssbk..",
        ".kbbwwwwwSswbbk.",
        ".kbkwwwwwSswkbk.",
        ".kbkwwwwwsswkbk.",
        "..kkwwwwwwwwkk..",
        "...kbwwwwwwbk...",
        "....kkkkkkkk....",
        "...yyy....yyy...",
    ]

    /// The hat is over the eyes.
    private static let sleeperRows = [
        5: "...kHHHHHHHhk...",
        6: "...kHHHHHHHhk...",
        7: "..kPPPPPPPPPpk..",
        8: "..kbwwwwwwwwbk..",
        9: "..kbeewyyweebk..",
    ]

    /// The hat is askew, and one eye winks.
    private static let pranksterRows = [
        0: "..........PP....",
        1: ".........PPPp...",
        2: "......kHHHhkp...",
        3: ".....kHHHHhk....",
        4: "....kHHHHHHhk...",
        8: "..kbwewwwwwwbk..",
        9: "..kbwewyyweebk..",
        10: "..kbcwYYYYwcbk..",
    ]

    /// Earmuffs instead of a hat.
    private static let skaterRows = [
        0: "................",
        1: "................",
        2: ".....kkkkkk.....",
        3: "....kHHHHHhk....",
        4: "...kHbbbbbbhk...",
        5: "..kHkbbbbbbkhk..",
        6: ".kHHkwwbbwwkHhk.",
        7: ".kHHkwwwwwwkHhk.",
        8: ".kHhbewwwwebhHk.",
        9: "..kkbewyywebkk..",
    ]

    /// Flippers up, eyes and beak wide open.
    private static let fallingRows = [
        6: "kk.kbwwbbwwbk.kk",
        7: "kbkbwwwwwwwwbkbk",
        8: "kbkbweewweewbkbk",
        9: "kbkbweeyyeewbkbk",
        10: ".kkbcwyrrywcbkk.",
        13: "...kwwwwwSswk...",
        14: "...kwwwwwSswk...",
        15: "...kwwwwwsswk...",
        16: "...kwwwwwwwwk...",
        19: "..yyy......yyy..",
    ]

    private static let kid = [
        ".....PP.....",
        "....PPPp....",
        "..kHHHHHhk..",
        ".kHHHHHHHhk.",
        "kHHHHHHHHHhk",
        "kPPPPPPPPPpk",
        ".kwewwwwewk.",
        ".kwewyywewk.",
        ".kcwwYYwwck.",
        "..kSSSSSsk..",
        ".kbwwwwSsbk.",
        ".kkwwwwsskk.",
        "..kkkkkkkk..",
        "..yyy..yyy..",
    ]

    private static let kidFalling = replacing(rowsOf: kid, with: [
        6: "kkweewweewkk",
        7: "bkweeyyeewkb",
        8: "kkcwyrrywckk",
        10: "..kwwwwSsk..",
        11: "..kwwwwssk..",
        13: ".yyy....yyy.",
    ])

    private static let stars = [
        "G...G",
        ".G...",
        "...G.",
    ]

    private static let shovel = [
        "......nn",
        ".....nn.",
        "....nn..",
        "...nn...",
        "..nn....",
        "kknn....",
        "kgggk...",
        "kggggk..",
        ".kgggk..",
        "..kkk...",
    ]

    private static let sleep = [
        "....zzzz",
        "......z.",
        ".zzz.z..",
        "...zzzzz",
        "..z.....",
        ".zzz....",
    ]

    private static let snowball = [
        ".oooo.",
        "oPPPPo",
        "oPPppo",
        "oPpppo",
        ".oooo.",
    ]

    private static let gift = [
        "..GG.GG...",
        "...GGG....",
        "rrrrGGrrrr",
        "rrrrGGrrrr",
        "HHHHGGHHHH",
        "HHHHGGHHHH",
        "HHHHGGHHHH",
    ]
}
