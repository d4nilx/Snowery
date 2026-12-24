struct SnowPile
{
    private(set) var heights: [Double]
    private let maxDifference = 2.0
    
    init(width: Int)
    {
        heights = Array(repeating: 0, count: width)
    }
    
    var totalSnow: Double
    {
        return heights.reduce(0,+);
    }
    
    mutating func add(_ amount: Double, at x: Int)
    {
        guard heights.indices.contains(x) else {return};
        heights[x] += amount;
    }
    
    /// Takes all the snow from these columns and returns how much it was.
    mutating func remove(from columns: Range<Int>) -> Double {
        var removed = 0.0
        for x in columns.clamped(to: heights.indices) {
            removed += heights[x]
            heights[x] = 0
        }
        return removed
    }

    /// Lowers columns that are above the limit, but never below it.
    mutating func melt(above limit: Double, by amount: Double) {
        for x in heights.indices where heights[x] > limit {
            heights[x] = max(limit, heights[x] - amount)
        }
    }

    mutating func settle() {
        guard heights.count >= 2 else { return }

        var changes = Array(repeating: 0.0, count: heights.count)

        for x in 0..<(heights.count - 1) {
            let difference = heights[x] - heights[x + 1]

            if difference > maxDifference {
                let transfer = (difference - maxDifference) / 4
                changes[x] -= transfer
                changes[x + 1] += transfer
            } else if difference < -maxDifference {
                let transfer = (-difference - maxDifference) / 4
                changes[x + 1] -= transfer
                changes[x] += transfer
            }
        }

        for x in heights.indices {
            heights[x] += changes[x]
        }
    }
}
