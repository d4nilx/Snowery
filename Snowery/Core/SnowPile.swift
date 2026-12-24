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
