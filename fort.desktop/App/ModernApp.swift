import SwiftUI

@available(macOS 13, *)
struct ModernApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

    var body: some Scene {
        mainWindows
            .windowToolbarStyle(.unified)
            .defaultSize(WindowPlacer.mainSize)
            .defaultPosition(.center)
            .commands {
                AppCommands(windows: AppEnvironment.shared.windows, preferences: AppEnvironment.shared.preferences)
            }
        detachedGroup(id: SceneID.detached)
        if #available(macOS 15, *) {
            detachedGroup(id: SceneID.placedDetached)
                .defaultWindowPlacement { _, context in
                    AppEnvironment.shared.windows.placementBesideParent(on: context.defaultDisplay)
                }
                .restorationBehavior(.disabled)
        }
        Settings {
            SettingsView()
                .fortEnvironment()
        }
    }

    private var mainWindows: some Scene {
        WindowGroup(id: SceneID.main) {
            MainWindow()
                .fortEnvironment()
        }
    }

    private func detachedGroup(id: String) -> some Scene {
        WindowGroup(id: id, for: Route.self) { $route in
            if let route = route {
                DetachedWindow(route: route)
                    .fortEnvironment()
            }
        }
        .windowToolbarStyle(.unified)
        .defaultSize(WindowPlacer.detachedSize)
    }
}
