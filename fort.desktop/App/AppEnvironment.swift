import Foundation

@MainActor
final class AppEnvironment {
    static let shared = AppEnvironment()

    let options: LaunchOptions
    let preferences: Preferences
    let windows: WindowRegistry

    init(options: LaunchOptions = .current) {
        self.options = options
        preferences = Preferences(defaults: options.defaults())
        windows = WindowRegistry(preferences: preferences, startPlace: options.place)
    }
}
