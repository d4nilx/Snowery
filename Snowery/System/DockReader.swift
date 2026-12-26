import AppKit

/// Finds out where the Dock is. macOS tells its height, but not its width,
/// so we ask which window is under a few points until we find both ends.
final class DockReader {
    private var lastFrame: CGRect?

    /// Nil if the Dock is hidden or not at the bottom of the screen.
    func currentFrame() -> CGRect? {
        guard let screen = NSScreen.primary?.frame, let visible = NSScreen.primary?.visibleFrame else { return nil }

        let height = visible.minY - screen.minY
        // A hidden Dock still reserves a few points.
        guard height > 10 else {
            lastFrame = nil
            return nil
        }

        // Something can cover the Dock for a moment. Then the last answer is still good.
        guard let dock = dockWindow(at: CGPoint(x: screen.midX, y: screen.minY + height / 2)) else { return lastFrame }

        let y = screen.minY + height / 2
        let left = edge(from: screen.midX, to: screen.minX, y: y, of: dock)
        let right = edge(from: screen.midX, to: screen.maxX, y: y, of: dock)
        lastFrame = CGRect(x: left, y: screen.minY, width: right - left, height: height)
        return lastFrame
    }

    /// The number of the Dock's window if it is at this point.
    private func dockWindow(at point: CGPoint) -> Int? {
        let number = NSWindow.windowNumber(at: point, belowWindowWithWindowNumber: 0)
        guard number > 0,
              let list = CGWindowListCopyWindowInfo(.optionIncludingWindow, CGWindowID(number)) as? [[String: Any]],
              let processID = list.first?[kCGWindowOwnerPID as String] as? pid_t,
              NSRunningApplication(processIdentifier: processID)?.bundleIdentifier == "com.apple.dock"
        else { return nil }
        return number
    }

    /// Binary search: `inside` is always on the Dock, `outside` is not.
    private func edge(from inside: Double, to outside: Double, y: Double, of dock: Int) -> Double {
        var inside = inside
        var outside = outside
        while abs(outside - inside) > 0.5 {
            let middle = (inside + outside) / 2
            if NSWindow.windowNumber(at: CGPoint(x: middle, y: y), belowWindowWithWindowNumber: 0) == dock {
                inside = middle
            } else {
                outside = middle
            }
        }
        return inside.rounded()
    }
}
