import AppKit

extension NSScreen {
    /// The screen with the menu bar. `NSScreen.main` is the one with keyboard focus instead.
    static var primary: NSScreen? { screens.first }
}
