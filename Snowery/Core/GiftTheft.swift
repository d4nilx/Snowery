import CoreGraphics

/// The Kid steals a present, enjoys it for a while and brings it back.
struct GiftTheft {
    enum Stage {
        case sneaking, escaping, enjoying, returning
    }

    /// Where the presents lie, in points from the trunk of the tree.
    static let giftOffsets = [-32.0, -10, 22, 44]

    /// An index in `giftOffsets`.
    let gift: Int
    var stage = Stage.sneaking

    var hasGift: Bool { stage != .sneaking }
}
