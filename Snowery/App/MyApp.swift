import SwiftUI

/// The entry point, like Program.cs. Creates the parts of the app and connects them.
@main struct MyApp: App {
    var body: some Scene {
        MenuBarExtra("Snowery", systemImage: "snowflake") {
            Button("Quit Snowery") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }
    }

    // TODO(#4): create an OverlayWindow with a SnowScene
}
