import SwiftUI

/// The entry point, like Program.cs.
@main struct MyApp: App {
    @NSApplicationDelegateAdaptor private var appDelegate: AppDelegate

    var body: some Scene {
        MenuBarExtra("Snowery", systemImage: "snowflake") {
            Button("Quit Snowery") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }
    }
}
