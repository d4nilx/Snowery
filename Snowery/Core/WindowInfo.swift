import Foundation

/// Another app's window on the screen. Y points up.
struct WindowInfo: Identifiable, Equatable {
    let id: Int
    var frame: CGRect
}
