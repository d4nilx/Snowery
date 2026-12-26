import SpriteKit

/// The drawings of the Christmas tree and everything around it. See PixelArt for how the letters work.
enum ChristmasArt {
    // MARK: - Tree

    /// The two textures take turns, so that the lights blink.
    static func treeTextures() -> [SKTexture] {
        let bright = color(0xFFF3B8), dim = color(0xE0A030)
        return [(bright, dim), (dim, bright)].map { first, second in
            PixelArt.texture(tree, palette: treeColors.merging(["p": first, "Y": second]) { _, new in new })
        }
    }

    /// k outline, l m d green from light to dark, w and o snow, n and N trunk,
    /// R B V O balls, G star, p and Y lights.
    private static let treeColors: [Character: NSColor] = [
        "k": 0x173A33, "l": 0x4DB66A, "m": 0x35904F, "d": 0x23704A,
        "w": 0xFFFFFF, "o": 0xCFE4F7, "n": 0x7A4A2A, "N": 0x5A3520,
        "R": 0xE2434B, "B": 0x4C9BE8, "V": 0x9B6BDF, "O": 0xF58A3C, "G": 0xFFD34E,
    ].mapValues { color($0) }

    // MARK: - Presents

    /// In the same order as `GiftTheft.giftOffsets`.
    static func gifts() -> [SKTexture] {
        [
            gift(width: 12, height: 8, paper: 0x4C9BE8, lid: 0x3578BE, ribbon: 0xFFFFFF),
            gift(width: 9, height: 6, paper: 0xE2434B, lid: 0xB62F3A, ribbon: 0xFFD34E),
            gift(width: 14, height: 6, paper: 0x9B6BDF, lid: 0x774ABB, ribbon: 0xFFD34E),
            gift(width: 7, height: 10, paper: 0xF2C94C, lid: 0xCF9F2B, ribbon: 0xE2434B),
        ]
    }

    /// A box with an outline, a darker lid, and a ribbon with a bow on top.
    private static func gift(width: Int, height: Int, paper: Int, lid: Int, ribbon: Int) -> SKTexture {
        let middle = width / 2
        var rows = [
            String((0..<width).map { $0 == middle - 2 || $0 == middle + 1 ? "G" : "." }),
            String((0..<width).map { (middle - 2...middle + 1).contains($0) ? "G" : "." }),
        ]
        for y in 0..<height {
            rows.append(String((0..<width).map { x -> Character in
                if y == 0 || y == height - 1 || x == 0 || x == width - 1 { return "k" }
                if x == middle || x == middle - 1 { return "G" }
                return y == 1 ? "h" : "H"
            }))
        }
        let palette = ["k": 0x1E2742, "H": paper, "h": lid, "G": ribbon] as [Character: Int]
        return PixelArt.texture(rows, palette: palette.mapValues { color($0) })
    }

    // MARK: - Chicks

    static let chickScarves = [0xE2434B, 0x4DB66A, 0x4C9BE8]

    static func chickTexture(_ state: Chick.State, scarf: Int) -> SKTexture {
        let rows = switch state {
        case .standing: chick
        case .hopping: hoppingChick
        case .napping: nappingChick
        }
        let palette: [Character: Int] = [
            "k": 0x2C3550, "b": 0x4A5674, "w": 0xF6F9FF, "e": 0x141828,
            "y": 0xF7A325, "g": 0xA9B6CC, "S": scarf,
        ]
        return PixelArt.texture(rows, palette: palette.mapValues { color($0) })
    }

    // MARK: - Fireworks

    static let fireworkColors: [NSColor] = [0xFFD34E, 0xFF5A63, 0x6FD98C, 0x6FB6FF, 0xC79BFF].map { color($0) }

    private static func color(_ hex: Int) -> NSColor {
        NSColor(
            red: Double(hex >> 16 & 0xFF) / 255,
            green: Double(hex >> 8 & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            alpha: 1
        )
    }

    // MARK: - Drawings

    private static let chick = [
        "...kkkk...",
        "..kbbbbk..",
        ".kbwbbwbk.",
        ".kwwwwwwk.",
        ".kwewwewk.",
        ".kwwyywwk.",
        ".kSSSSSSk.",
        "kggwwwwSgk",
        "kggwwwwggk",
        ".kggggggk.",
        "..yy..yy..",
    ]

    private static let hoppingChick = [
        "...kkkk...",
        "..kbbbbk..",
        ".kbwbbwbk.",
        ".kwwwwwwk.",
        "kkwewwewkk",
        "gkwwyywwkg",
        ".kSSSSSSk.",
        ".kgwwwwSk.",
        ".kgwwwwgk.",
        ".kggggggk.",
        ".yy....yy.",
    ]

    private static let nappingChick = [
        "...kkkk...",
        "..kbbbbk..",
        ".kbwbbwbk.",
        ".kwwwwwwk.",
        ".keewweek.",
        ".kwwyywwk.",
        ".kSSSSSSk.",
        "kggwwwwSgk",
        "kggwwwwggk",
        ".kggggggk.",
        "..yy..yy..",
    ]

    private static let tree = [
        "...................G...................",
        "...................G...................",
        "...............GGGGwGGGG...............",
        "................GGwwwGG................",
        ".................GGGGG.................",
        ".................GG.GG.................",
        "................G.kmk.G................",
        "..................kmk..................",
        ".................klmmk.................",
        "................klmmmdk................",
        "................klmmmdk................",
        "...............wRlmmmmdk...............",
        "..............kRRlmmmmddk..............",
        "..............kpYlmmmmddk..............",
        "............wwlwlmpYmmwwdw.............",
        "............oololmmmmpYodok............",
        "............kkklkkkmkkkdpkk............",
        ".............klllmmmmmmddk.............",
        ".............klllmmmmmmwBk.............",
        "............kllllmmmmmmBBdk............",
        "...........klwVllmmmmmmmdddk...........",
        "..........kllVVlmmmmmmmmddddk..........",
        "..........klpYlpYmmmmmmmddddk..........",
        "........wwlwlwwlmmpYmpmmwdwdww.........",
        "........oololoolmmmmmmYmpYodook........",
        "........kkk.kkklkkkmkkkdkkkpkkk........",
        "...........klllllmmmmmmmdddk...........",
        "..........klllllmmwOmmmmddddk..........",
        ".........kllllllmmOOmmmmmddddk.........",
        ".........kllllllmmmmmmmmmddwRk.........",
        "........kwRlllllmmmmmmmmmddRRdk........",
        ".......klRRlpYlpmmmmmmmmmmdddddk.......",
        "......wwlwlwwllmYmpYmpYmmmwwdwdww......",
        ".....koololoollmmmmmmmmmpYopYodook.....",
        "....kkk.kkklkkklkkkmkkkmkkkdkkp.kkk....",
        ".........kllllllmmmmmmmmmddddk.........",
        "........klllllllmmmmmmmmmdddddk........",
        ".......kllllwBlmmmmmmmmmwVdddddk.......",
        "......klllllBBlmmmmmmmmmVVddddddk......",
        "......kllllllllmmmmmmmmmmmddddddk......",
        ".....kpYlpYlpYlmmmmmmmmmmmmddddwOk.....",
        "....klwRllllllmpYmpYmpYmmmmddddOOdk....",
        "..wkwwRRlwwlwlmmmmmwRmmmpYmpYwpYwdww...",
        "..oloololoololmmmmmRRmmmmmmodoodopook..",
        ".kk.kkk.kkk.kkk.kkk.kkk.kkk.kkk.kkk.kk.",
        "................NnnnNNN................",
        "................NnnnNNN................",
        "................NnnnNNN................",
        "................NnnnNNN................",
        "................NnnnNNN................",
        "................NnnnNNN................",
        "................NnnnNNN................",
    ]
}
