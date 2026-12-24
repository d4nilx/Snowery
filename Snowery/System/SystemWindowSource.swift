import AppKit

/// Справжні вікна macOS.
struct SystemWindowSource: WindowSource {
    func currentWindows() -> [WindowInfo] {
        // TODO: крок 2 - CGWindowListCopyWindowInfo і перевернути вісь Y
        []
    }
}
