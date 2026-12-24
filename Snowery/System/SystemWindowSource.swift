import AppKit

/// The real macOS windows.
struct SystemWindowSource: WindowSource {
    func currentWindows() -> [WindowInfo] {
        // TODO(#5): call CGWindowListCopyWindowInfo and flip the Y axis
        []
    }
}
