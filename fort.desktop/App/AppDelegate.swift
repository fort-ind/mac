import AppKit
import Combine

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var appearanceObserver: AnyCancellable?
    private lazy var dockMenu = DockMenu(windows: AppEnvironment.shared.windows)

    func applicationDidFinishLaunching(_ notification: Notification) {
        let environment = AppEnvironment.shared
        appearanceObserver = environment.preferences.$appearance.sink { appearance in
            NSApp.appearance = (environment.options.appearance ?? appearance).nsAppearance
        }
        environment.windows.startSwipes()
        AppLog.info("Launched \(AppInfo.version) on macOS \(AppInfo.system), tier \(Tier.current.name)")
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        hasVisibleWindows || AppEnvironment.shared.windows.reopen()
    }

    func applicationDockMenu(_ sender: NSApplication) -> NSMenu? {
        dockMenu.make()
    }
}
