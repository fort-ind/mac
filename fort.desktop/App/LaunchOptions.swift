import Foundation

struct LaunchOptions: Equatable, Sendable {
    static let fixtureSuite = "\(AppInfo.identifier).fixtures"

    let usesFixtures: Bool
    let keepsFixtureState: Bool
    let appearance: Appearance?
    let place: Place?

    init(environment: [String: String]) {
        usesFixtures = environment["FORT_FIXTURES"] == "1"
        keepsFixtureState = environment["FORT_KEEP_STATE"] == "1"
        appearance = environment["FORT_APPEARANCE"].flatMap(Appearance.init(rawValue:))
        place = environment["FORT_ROUTE"].flatMap(Place.init(code:))
    }

    static var current: LaunchOptions {
        #if DEBUG
        LaunchOptions(environment: ProcessInfo.processInfo.environment)
        #else
        LaunchOptions(environment: [:])
        #endif
    }

    func defaults() -> UserDefaults {
        guard usesFixtures, let defaults = UserDefaults(suiteName: Self.fixtureSuite) else { return .standard }
        if !keepsFixtureState {
            defaults.removePersistentDomain(forName: Self.fixtureSuite)
        }
        return defaults
    }
}
