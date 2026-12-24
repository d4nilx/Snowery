import CoreGraphics
import Foundation

/// The top edge of a window, split into columns that snow can land on.
struct WindowEdge {
    /// How wide one column of snow is, in points.
    static let columnWidth = 4.0

    let windowID: WindowInfo.ID
    let frame: CGRect
    /// For every column: true if no other window covers it.
    let visibleColumns: [Bool]

    static func columnCount(for window: WindowInfo) -> Int {
        Int(window.frame.width / columnWidth)
    }

    /// `windowsInFront` are the windows that can cover this one.
    init(window: WindowInfo, windowsInFront: ArraySlice<WindowInfo>) {
        windowID = window.id
        frame = window.frame

        // Only windows that cross the height of this edge can hide a part of it.
        let covers = windowsInFront.map(\.frame).filter { $0.minY <= window.frame.maxY && window.frame.maxY < $0.maxY }
        visibleColumns = (0..<Self.columnCount(for: window)).map { column in
            let x = window.frame.minX + (Double(column) + 0.5) * Self.columnWidth
            return !covers.contains { $0.minX <= x && x < $0.maxX }
        }
    }

    /// The visible column at this x, or nil if there is none.
    func column(at x: Double) -> Int? {
        let column = Int(((x - frame.minX) / Self.columnWidth).rounded(.down))
        guard visibleColumns.indices.contains(column), visibleColumns[column] else { return nil }
        return column
    }
}
