/// Where the windows come from: the real system, or a fake one for tests.
protocol WindowSource {
    /// Visible windows, from front to back.
    func currentWindows() -> [WindowInfo]
}
