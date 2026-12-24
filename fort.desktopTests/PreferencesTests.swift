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

        #expect(first.section == .home)
        #expect(first.textSize == .actual)
        #expect(!first.hasSeenWelcome)
        first.section = .timeline(.local)
        first.textSize = first.textSize.bigger.bigger
        first.hasSeenWelcome = true
        let second = Preferences(defaults: defaults)
        #expect(second.section == .timeline(.local))
        #expect(second.textSize.step == 2)
        #expect(second.hasSeenWelcome)
        defaults.set("chat", forKey: Preferences.Key.section)
        defaults.set(99, forKey: Preferences.Key.textSize)
        let third = Preferences(defaults: defaults)
        #expect(third.section == .home)
        #expect(third.textSize.step == TextSize.steps.upperBound)
    }

    @Test func textSizeStopsAtItsLimits() {
        #expect(TextSize.scales.count == TextSize.steps.count)
        #expect(TextSize.actual.scale == 1)
        #expect(TextSize(step: 5).bigger == TextSize(step: 5))
        #expect(TextSize(step: -2).smaller == TextSize(step: -2))
        #expect(TextSize.scales == TextSize.scales.sorted())
    }
}
