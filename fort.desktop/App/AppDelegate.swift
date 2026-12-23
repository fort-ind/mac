import AppKit
import Combine

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var appearanceObserver: AnyCancellable?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let environment = AppEnvironment.shared
        appearanceObserver = environment.preferences.$appearance.sink { appearance in
            NSApp.appearance = (environment.options.appearance ?? appearance).nsAppearance
        }
        AppLog.info("Launched \(AppInfo.version) on macOS \(AppInfo.system), tier \(Tier.current.name)")
    }
}
