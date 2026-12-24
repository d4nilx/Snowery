import AppKit

/// Finds out where the Dock is. macOS tells its height, but not its width,
/// so the width is an estimate based on the number of icons.
struct DockReader {
    /// Nil if the Dock is hidden or not at the bottom of the screen.
    func currentFrame() -> CGRect? {
        guard let screen = NSScreen.primary else { return nil }

        let height = screen.visibleFrame.minY - screen.frame.minY
        // A hidden Dock still reserves a few points.
        guard height > 10 else { return nil }

        let width = min(estimatedWidth(dockHeight: height), screen.frame.width)
        return CGRect(x: screen.frame.midX - width / 2, y: screen.frame.minY, width: width, height: height)
    }

    private func estimatedWidth(dockHeight: Double) -> Double {
        // Reading these needs the entitlement in Snowery.entitlements.
        let settings = UserDefaults(suiteName: "com.apple.dock")
        let pinnedApps = settings?.array(forKey: "persistent-apps") ?? []
        let folders = settings?.array(forKey: "persistent-others") ?? []
        let iconSize = settings?.object(forKey: "tilesize") as? Double ?? dockHeight * 0.6

        let pinnedIDs = Set(pinnedApps.compactMap(bundleID))
        let otherRunningApps = NSWorkspace.shared.runningApplications.filter {
            $0.activationPolicy == .regular
                && $0.bundleIdentifier != "com.apple.finder"
                && !pinnedIDs.contains($0.bundleIdentifier ?? "")
        }

        // Finder and the Trash are always there.
        let iconCount = pinnedApps.count + folders.count + otherRunningApps.count + 2
        let iconSpacing = iconSize * 0.14
        let separator = iconSize * 0.4
        let padding = iconSize * 0.3
        return Double(iconCount) * (iconSize + iconSpacing) + separator + padding
    }

    private func bundleID(of app: Any) -> String? {
        let tile = (app as? [String: Any])?["tile-data"] as? [String: Any]
        return tile?["bundle-identifier"] as? String
    }
}
