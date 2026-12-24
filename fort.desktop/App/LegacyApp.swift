import SwiftUI

struct LegacyApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

    var body: some Scene {
        WindowGroup(id: SceneID.main) {
            MainWindow()
                .fortEnvironment()
        }
        .windowToolbarStyle(UnifiedWindowToolbarStyle())
        .commands {
            AppCommands(windows: AppEnvironment.shared.windows, preferences: AppEnvironment.shared.preferences)
        }
        Settings {
            SettingsView()
                .fortEnvironment()
        }
    }
}
