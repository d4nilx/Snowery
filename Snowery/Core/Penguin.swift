import Foundation

struct Penguin: Identifiable {
    enum State: Equatable {
        case walking(windowID: WindowInfo.ID)
        case falling
        case onDock
    }

    let id: Int
    var position: CGPoint
    var state: State

    mutating func update(deltaTime: TimeInterval, windows: [WindowInfo]) {
        // TODO(#7): walk along the edge, fall if the window is gone
    }
}
