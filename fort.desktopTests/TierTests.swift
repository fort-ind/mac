import Foundation
import Testing
@testable import fort_desktop

struct TierTests {
    @Test(arguments: Tier.allCases, Tier.allCases)
    func requestOnlyLowers(system: Tier, requested: Tier) {
        #expect(Tier.resolve(system: system, requested: requested.name) == min(system, requested))
    }

    @Test(arguments: [nil, "", "native", "BigSur", "tahoe"])
    func unknownRequestKeepsSystem(requested: String?) {
        #expect(Tier.resolve(system: .middle, requested: requested) == .middle)
    }

    @Test func disabledFeaturesAreRead() throws {
        let suite = "TierTests.disabledFeatures"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        #expect(SequoiaFeature.disabled(in: defaults).isEmpty)
        defaults.set(["feedScroll", "nonsense", "animatedText"], forKey: SequoiaFeature.disabledKey)
        #expect(SequoiaFeature.disabled(in: defaults) == [.feedScroll, .animatedText])
    }

    @Test func launchOptions() {
        let empty = LaunchOptions(environment: [:])
        #expect(!empty.usesFixtures)
        #expect(empty.appearance == nil)
        let full = LaunchOptions(environment: ["FORT_FIXTURES": "1", "FORT_APPEARANCE": "dark"])
        #expect(full.usesFixtures)
        #expect(full.appearance == .dark)
        #expect(empty.place == nil)
        #expect(LaunchOptions(environment: ["FORT_ROUTE": "note:1"]).place == .route(.note("1")))
        #expect(LaunchOptions(environment: ["FORT_ROUTE": "timeline:home"]).place == .section(.timeline(.home)))
    }
}
