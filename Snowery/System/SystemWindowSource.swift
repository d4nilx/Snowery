import AppKit

/// The real macOS windows.
struct SystemWindowSource: WindowSource {
    /// Some apps keep tiny helper windows around. Nobody wants snow on those.
    private let minimumSize = CGSize(width: 100, height: 50)

    func currentWindows() -> [WindowInfo] {
        guard let screenHeight = NSScreen.primary?.frame.height,
              let list = CGWindowListCopyWindowInfo(
                  [.optionOnScreenOnly, .excludeDesktopElements],
                  kCGNullWindowID
              ) as? [[String: Any]]
        else { return [] }

        // The system already sorts the list from front to back.
        // compactMap is Select that also drops nil results.
        return list.compactMap { windowInfo(from: $0, screenHeight: screenHeight) }
    }

    /// Returns nil for windows we don't care about.
    private func windowInfo(from entry: [String: Any], screenHeight: CGFloat) -> WindowInfo? {
        guard let id = entry[kCGWindowNumber as String] as? Int,
              let processID = entry[kCGWindowOwnerPID as String] as? Int32,
              let layer = entry[kCGWindowLayer as String] as? Int,
              let alpha = entry[kCGWindowAlpha as String] as? Double,
              let bounds = entry[kCGWindowBounds as String] as? NSDictionary,
              var frame = CGRect(dictionaryRepresentation: bounds)
        else { return nil }

        // Normal windows live on layer 0. The Dock, the menu bar and menus are above it.
        guard layer == 0,
              alpha > 0,
              processID != ProcessInfo.processInfo.processIdentifier,
              frame.width >= minimumSize.width,
              frame.height >= minimumSize.height
        else { return nil }

        // The system counts Y down from the top of the primary screen, we count up from its bottom.
        frame.origin.y = screenHeight - frame.maxY
        return WindowInfo(id: id, frame: frame)
    }
}
