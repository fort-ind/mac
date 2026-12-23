import Foundation

struct LaunchOptions: Equatable, Sendable {
    let usesFixtures: Bool
    let appearance: Appearance?

    init(environment: [String: String]) {
        usesFixtures = environment["FORT_FIXTURES"] == "1"
        appearance = environment["FORT_APPEARANCE"].flatMap(Appearance.init(rawValue:))
    }

    static var current: LaunchOptions {
        #if DEBUG
        LaunchOptions(environment: ProcessInfo.processInfo.environment)
        #else
        LaunchOptions(environment: [:])
        #endif
    }
}
