import SwiftUI

@available(macOS 13, *)
struct ModernApp: App {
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
