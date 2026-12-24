import SwiftUI

/// The entry point, like Program.cs.
@main struct MyApp: App {
    @NSApplicationDelegateAdaptor private var appDelegate: AppDelegate
    /// Saved between launches.
    @AppStorage(AppDelegate.snowfallKey) private var snowfall = Snowfall.normal

    var body: some Scene {
        MenuBarExtra("Snowery", systemImage: "snowflake") {
            Picker("Snowfall", selection: $snowfall) {
                ForEach(Snowfall.allCases) { snowfall in
                    Text(snowfall.rawValue.capitalized)
                }
            }
            .pickerStyle(.inline)

            Button("Clear Snow") {
                appDelegate.clearSnow()
            }

            Divider()

            Button("Quit Snowery") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }
        .onChange(of: snowfall) { _, newValue in
            appDelegate.setSnowfall(newValue)
        }
    }
}
