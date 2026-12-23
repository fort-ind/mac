import Foundation
import Testing
@testable import fort_desktop

@MainActor
struct PreferencesTests {
    @Test func defaultsThenStoredThenInvalid() throws {
        let suite = "PreferencesTests"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        defer { defaults.removePersistentDomain(forName: suite) }

        let first = Preferences(defaults: defaults)
        #expect(first.appearance == .system)
        first.appearance = .dark
        #expect(Preferences(defaults: defaults).appearance == .dark)
        defaults.set("purple", forKey: Preferences.Key.appearance)
        #expect(Preferences(defaults: defaults).appearance == .system)
    }
}
