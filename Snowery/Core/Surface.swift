import CoreGraphics
import Foundation

/// Something snow can lie on: its top edge, split into columns.
struct Surface {
    enum ID: Hashable {
        case window(WindowInfo.ID)
        case dock
        /// The bottom of the screen.
        case ground
    }

    /// How wide one column of snow is, in points.
    static let columnWidth = 4.0

    let id: ID
    let frame: CGRect
    /// For every column: true if nothing in front covers it.
    let visibleColumns: [Bool]

    /// `framesInFront` are the frames of everything that can cover this surface.
    init(id: ID, frame: CGRect, framesInFront: [CGRect]) {
        self.id = id
        self.frame = frame

        // Only frames that cross the height of this edge can hide a part of it.
        let covers = framesInFront.filter { $0.minY <= frame.maxY && frame.maxY < $0.maxY }
        visibleColumns = (0..<Int(frame.width / Self.columnWidth)).map { column in
            let x = frame.minX + (Double(column) + 0.5) * Self.columnWidth
            return !covers.contains { $0.minX <= x && x < $0.maxX }
        }
    }

    var columnCount: Int { visibleColumns.count }

    /// The visible column at this x, or nil if there is none.
    func column(at x: Double) -> Int? {
        let column = Int(((x - frame.minX) / Self.columnWidth).rounded(.down))
        guard visibleColumns.indices.contains(column), visibleColumns[column] else { return nil }
        return column
    }
}
