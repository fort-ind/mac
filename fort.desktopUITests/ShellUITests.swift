import XCTest

@MainActor
final class ShellUITests: XCTestCase {
    private static let tiers = ["bigsur", "middle", "sequoia"]

    private static var system: Int {
        if #available(macOS 15, *) {
            return 2
        } else if #available(macOS 13, *) {
            return 1
        } else {
            return 0
        }
    }

    func testBigSurLight() throws {
        try checkShell(tier: 0, appearance: "light")
    }

    func testBigSurDark() throws {
        try checkShell(tier: 0, appearance: "dark")
    }

    func testMiddleLight() throws {
        try checkShell(tier: 1, appearance: "light")
    }

    func testMiddleDark() throws {
        try checkShell(tier: 1, appearance: "dark")
    }

    func testSequoiaLight() throws {
        try checkShell(tier: 2, appearance: "light")
    }

    func testSequoiaDark() throws {
        try checkShell(tier: 2, appearance: "dark")
    }

    private func checkShell(tier: Int, appearance: String) throws {
        let name = Self.tiers[tier]
        try XCTSkipIf(tier > Self.system, "\(name) does not run on this Mac")
        continueAfterFailure = false

        let app = XCUIApplication()
        app.launchArguments = ["-ApplePersistenceIgnoreState", "YES"]
        app.launchEnvironment["FORT_FIXTURES"] = "1"
        app.launchEnvironment["FORT_APPEARANCE"] = appearance
        app.launchEnvironment["FORT_TIER"] = tier < Self.system ? name : nil
        app.launch()
        defer { app.terminate() }

        let window = app.windows.firstMatch
        XCTAssertTrue(window.waitForExistence(timeout: 15))
        let badge = app.staticTexts["debug.tier"]
        XCTAssertTrue(badge.waitForExistence(timeout: 5))
        let text = (badge.value as? String) ?? badge.label
        XCTAssertTrue(text.contains("Tier: \(name) "), text)

        attach(window, name: "\(name)-\(appearance)-home")
        app.staticTexts["sidebar.games"].firstMatch.click()
        XCTAssertTrue(app.windows["Games"].waitForExistence(timeout: 5))
        attach(window, name: "\(name)-\(appearance)-games")

        if #available(macOS 14, *) {
            try audit(app)
        }
    }

    @available(macOS 14, *)
    private func audit(_ app: XCUIApplication) throws {
        continueAfterFailure = true
        let title = app.windows.firstMatch.title
        try app.performAccessibilityAudit { issue in
            if Self.belongsToSystem(issue, windowTitle: title) {
                return true
            }
            let element = issue.element.map { "\($0.debugDescription.prefix(600))" } ?? "no element"
            print("AUDIT \(issue.compactDescription): \(issue.detailedDescription) \(element)")
            return false
        }
    }

    @available(macOS 14, *)
    private static func belongsToSystem(_ issue: XCUIAccessibilityAuditIssue, windowTitle: String) -> Bool {
        guard let element = issue.element else { return true }
        let isUnnamed = element.identifier.isEmpty && element.label.isEmpty
        switch issue.auditType {
        case .sufficientElementDescription, .parentChild:
            return [.group, .touchBar].contains(element.elementType) && isUnnamed
        case .contrast:
            let isTitle = isUnnamed && element.value as? String == windowTitle
            return isTitle || element.identifier.hasPrefix("sidebar.")
        default:
            return false
        }
    }

    private func attach(_ element: XCUIElement, name: String) {
        let attachment = XCTAttachment(screenshot: element.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
