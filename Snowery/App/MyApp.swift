import SwiftUI

/// Точка входу, як Program.cs. Тут створюємо й з'єднуємо частини програми.
@main struct MyApp: App {
    var body: some Scene {
        MenuBarExtra("Snowery", systemImage: "snowflake") {
            Button("Quit Snowery") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }
    }

    // TODO: крок 1 - створити OverlayWindow зі SnowScene
}
