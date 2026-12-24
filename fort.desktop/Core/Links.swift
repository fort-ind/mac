import AppKit

enum Links {
    static let site = URL(string: "https://fort1nd.com")!
    static let source = URL(string: "https://github.com/fort-ind/mac")!
    static let help = URL(string: "https://github.com/fort-ind/mac#readme")!
    static let releases = URL(string: "https://github.com/fort-ind/mac/releases")!
    static let issues = URL(string: "https://github.com/fort-ind/mac/issues")!

    @MainActor
    static func open(_ url: URL) {
        NSWorkspace.shared.open(url)
    }
}
