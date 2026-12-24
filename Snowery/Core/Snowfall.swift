/// How hard it snows. The raw value is what we save in the settings.
enum Snowfall: String, CaseIterable, Identifiable {
    case off, light, normal, blizzard

    var id: Self { self }

    var snowflakeCount: Int {
        switch self {
        case .off: 0
        case .light: 60
        case .normal: 150
        case .blizzard: 400
        }
    }
}
