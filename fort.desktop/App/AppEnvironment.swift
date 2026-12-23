import Foundation

@MainActor
final class AppEnvironment {
    static let shared = AppEnvironment()

    let options: LaunchOptions
    let preferences: Preferences

    init(options: LaunchOptions = .current, preferences: Preferences = Preferences()) {
        self.options = options
        self.preferences = preferences
    }
}
