import Foundation

/// Watches the windows and reports when something has changed.
final class WindowTracker {
    private let source: WindowSource
    private let onChange: ([WindowInfo], TimeInterval) -> Void
    private var lastWindows: [WindowInfo] = []
    private var lastCheck = ContinuousClock.now
    private var task: Task<Void, Never>?

    /// `onChange` receives the windows and the seconds since the previous check.
    init(source: WindowSource, onChange: @escaping ([WindowInfo], TimeInterval) -> Void) {
        self.source = source
        self.onChange = onChange
    }

    deinit {
        task?.cancel()
    }

    func start() {
        guard task == nil else { return }

        // Like `while (true) await Task.Delay(...)` in C#. It stays on the main thread.
        task = Task { [weak self] in
            while !Task.isCancelled {
                guard let delay = self?.check() else { return }
                try? await Task.sleep(for: delay)
            }
        }
    }

    /// Returns how long to wait before the next check: short while windows move, long when they rest.
    private func check() -> Duration {
        let now = ContinuousClock.now
        let elapsed = (now - lastCheck) / .seconds(1)
        lastCheck = now

        let windows = source.currentWindows()
        guard windows != lastWindows else { return .milliseconds(250) }

        lastWindows = windows
        onChange(windows, elapsed)
        return .milliseconds(33)
    }
}
