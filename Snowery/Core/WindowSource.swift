/// Звідки беремо вікна: справжня система або фейк для тестів.
protocol WindowSource {
    /// Видимі вікна від переднього до заднього.
    func currentWindows() -> [WindowInfo]
}
