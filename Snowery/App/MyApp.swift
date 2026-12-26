import SwiftUI

/// The entry point, like Program.cs.
@main struct MyApp: App {
    @NSApplicationDelegateAdaptor private var appDelegate: AppDelegate
    /// Saved between launches.
    @AppStorage(AppDelegate.snowfallKey) private var snowfall = Snowfall.normal
    @AppStorage(AppDelegate.penguinsKey) private var showsPenguins = true
    @AppStorage(AppDelegate.treeKey) private var showsTree = AppDelegate.isTreeSeason

    var body: some Scene {
        MenuBarExtra("Snowery", systemImage: "snowflake") {
            Picker("Snowfall", selection: $snowfall) {
                ForEach(Snowfall.allCases) { snowfall in
                    Text(snowfall.rawValue.capitalized)
                }
            }
            .pickerStyle(.inline)

            Toggle("Penguins", isOn: $showsPenguins)
            Toggle("Christmas Tree", isOn: $showsTree)

            Divider()

            Button("Launch Fireworks") {
                appDelegate.launchFireworks()
            }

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
        .onChange(of: showsPenguins) { _, newValue in
            appDelegate.setPenguins(newValue)
        }
        .onChange(of: showsTree) { _, newValue in
            appDelegate.setTree(newValue)
        }
    }
}
