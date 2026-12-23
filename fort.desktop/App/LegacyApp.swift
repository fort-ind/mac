import SwiftUI

struct LegacyApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(AppEnvironment.shared.preferences)
        }
        .commands {
            AppCommands()
        }
    }
}
