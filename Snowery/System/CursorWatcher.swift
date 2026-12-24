import AppKit

/// Tells when the cursor enters or leaves a place where we want to catch clicks.
final class CursorWatcher {
    private let shouldCatch: (CGPoint) -> Bool
    private let onChange: (Bool) -> Void
    private var isCatching = false
    private var monitor: Any?
    private var task: Task<Void, Never>?

    init(shouldCatch: @escaping (CGPoint) -> Bool, onChange: @escaping (Bool) -> Void) {
        self.shouldCatch = shouldCatch
        self.onChange = onChange
    }

    func start() {
        guard monitor == nil else { return }
        // Sees mouse moves over other apps. Unlike with the keyboard, no permission is needed.
        monitor = NSEvent.addGlobalMonitorForEvents(matching: .mouseMoved) { [weak self] _ in
            self?.check()
        }
    }

    func check() {
        let newValue = shouldCatch(NSEvent.mouseLocation)
        guard newValue != isCatching else { return }
        isCatching = newValue
        onChange(newValue)

        // While we catch clicks, the monitor is silent, because the moves go to us. So we ask ourselves.
        task?.cancel()
        guard newValue else { return }
        task = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(33))
                guard !Task.isCancelled, let self else { return }
                check()
            }
        }
    }
}
