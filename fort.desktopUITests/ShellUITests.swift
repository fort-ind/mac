import XCTest

@MainActor
final class ShellUITests: XCTestCase {
    private static let tiers = ["bigsur", "middle", "sequoia"]

    private static let sidebar: [(id: String, title: String, key: String?, modifiers: XCUIElement.KeyModifierFlags)] = [
        ("home", "Home", "h", [.command, .shift]),
        ("games", "Games", "g", [.command, .shift]),
        ("timeline:home", "For You", "1", .command),
        ("timeline:following", "Following", "2", .command),
        ("timeline:local", "Local", "3", .command),
        ("timeline:social", "Social", "4", .command),
        ("timeline:global", "Global", "5", .command),
        ("notifications", "Notifications", "6", .command),
        ("scheduled", "Scheduled", nil, []),
        ("profile", "Profile", "7", .command)
    ]

    private static var system: Int {
        if #available(macOS 15, *) {
            return 2
        } else if #available(macOS 13, *) {
            return 1
        } else {
            return 0
        }
    }

    private var app: XCUIApplication!

    override func setUp() async throws {
        continueAfterFailure = true
    }

    override func tearDown() async throws {
        app?.terminate()
        app = nil
    }

    func testBigSurLight() throws { try checkScreens(tier: 0, appearance: "light") }
    func testBigSurDark() throws { try checkScreens(tier: 0, appearance: "dark") }
    func testBigSurNavigation() throws { try checkNavigation(tier: 0) }
    func testBigSurWindows() throws { try checkWindows(tier: 0) }
    func testBigSurRestore() throws { try checkRestore(tier: 0) }
    func testMiddleLight() throws { try checkScreens(tier: 1, appearance: "light") }
    func testMiddleDark() throws { try checkScreens(tier: 1, appearance: "dark") }
    func testMiddleNavigation() throws { try checkNavigation(tier: 1) }
    func testMiddleWindows() throws { try checkWindows(tier: 1) }
    func testMiddleRestore() throws { try checkRestore(tier: 1) }
    func testSequoiaLight() throws { try checkScreens(tier: 2, appearance: "light") }
    func testSequoiaDark() throws { try checkScreens(tier: 2, appearance: "dark") }
    func testSequoiaNavigation() throws { try checkNavigation(tier: 2) }
    func testSequoiaWindows() throws { try checkWindows(tier: 2) }
    func testSequoiaRestore() throws { try checkRestore(tier: 2) }

    private func checkScreens(tier: Int, appearance: String) throws {
        let name = "\(Self.tiers[tier])-\(appearance)"
        try launch(tier: tier, appearance: appearance, seenWelcome: false)

        XCTAssertTrue(app.staticTexts["welcome.title"].waitForExistence(timeout: 5))
        attach(app.windows.firstMatch, name: "\(name)-welcome")
        try audit()
        app.typeKey(.return, modifierFlags: [])
        XCTAssertTrue(app.staticTexts["welcome.title"].waitForNonExistence(timeout: 5))

        let badge = app.staticTexts["debug.tier"]
        XCTAssertTrue(badge.waitForExistence(timeout: 5))
        XCTAssertTrue(text(of: badge).contains("Tier: \(Self.tiers[tier]) "), text(of: badge))
        attach(app.windows.firstMatch, name: "\(name)-home")

        element("debug.sample.note").click()
        waitForTitle("Thread")
        attach(app.windows.firstMatch, name: "\(name)-thread")
        try audit()

        app.typeKey(",", modifierFlags: .command)
        let settings = app.windows["General"]
        XCTAssertTrue(settings.waitForExistence(timeout: 5))
        attach(settings, name: "\(name)-settings")
        for tab in ["Account", "Privacy", "Notifications", "Storage"] {
            app.windows.toolbars.descendants(matching: .any)[tab].firstMatch.click()
            XCTAssertTrue(app.windows[tab].waitForExistence(timeout: 5), tab)
        }
        try audit()
    }

    private func checkNavigation(tier: Int) throws {
        try launch(tier: tier)
        for item in Self.sidebar {
            app.staticTexts["sidebar.\(item.id)"].firstMatch.click()
            waitForTitle(item.title)
        }
        for item in Self.sidebar {
            guard let key = item.key else { continue }
            app.typeKey(key, modifierFlags: item.modifiers)
            waitForTitle(item.title)
        }

        let back = element("toolbar.back")
        let forward = element("toolbar.forward")
        XCTAssertFalse(back.exists)
        element("debug.sample.note").click()
        waitForTitle("Thread")
        element("debug.sample.user").click()
        waitForTitle("Profile")
        app.typeKey("[", modifierFlags: .command)
        waitForTitle("Thread")
        app.typeKey("]", modifierFlags: .command)
        waitForTitle("Profile")
        back.click()
        waitForTitle("Thread")
        XCTAssertTrue(forward.isEnabled)

        app.typeKey("1", modifierFlags: .command)
        waitForTitle("For You")
        app.staticTexts["sidebar.profile"].firstMatch.click()
        waitForTitle("Thread")
        app.staticTexts["sidebar.profile"].firstMatch.click()
        waitForTitle("Profile")

        app.typeKey("s", modifierFlags: [.command, .control])
        XCTAssertTrue(app.staticTexts["sidebar.games"].firstMatch.waitForNonExistence(timeout: 5))
        app.typeKey("s", modifierFlags: [.command, .control])
        XCTAssertTrue(app.staticTexts["sidebar.games"].firstMatch.waitForExistence(timeout: 5))

        app.typeKey("f", modifierFlags: .command)
        app.typeText("flash")
        XCTAssertEqual(app.searchFields.firstMatch.value as? String, "flash")
    }

    private func checkWindows(tier: Int) throws {
        try launch(tier: tier)
        app.typeKey("n", modifierFlags: [.command, .option])
        waitForWindows(2)
        element("debug.sample.note").click()
        waitForTitle("Thread")
        app.typeKey("o", modifierFlags: [.command, .option])
        waitForWindows(3)
        app.typeKey("w", modifierFlags: [.command, .option])
        waitForWindows(0)
        XCTAssertEqual(app.state, .runningForeground)

        app.typeKey("5", modifierFlags: .command)
        waitForTitle("Global")
        waitForWindows(1)
        app.typeKey("w", modifierFlags: .command)
        waitForWindows(0)
        app.menuBars.menuBarItems["Help"].click()
        app.menuBars.menuItems["Show Welcome"].click()
        XCTAssertTrue(app.staticTexts["welcome.title"].waitForExistence(timeout: 5))
        waitForWindows(1)
    }

    private func checkRestore(tier: Int) throws {
        try launch(tier: tier)
        app.typeKey("3", modifierFlags: .command)
        waitForTitle("Local")
        let sample = app.staticTexts["place.sample"].firstMatch
        let height = sample.frame.height
        app.typeKey("+", modifierFlags: .command)
        app.typeKey("+", modifierFlags: .command)
        app.terminate()

        try launch(tier: tier, keepsState: true)
        waitForTitle("Local")
        XCTAssertGreaterThan(app.staticTexts["place.sample"].firstMatch.frame.height, height)
        app.typeKey("0", modifierFlags: .command)
        app.terminate()

        try launch(tier: tier, route: "note:1")
        waitForTitle("Thread")
        app.typeKey("[", modifierFlags: .command)
        waitForTitle("Home")
    }

    private func launch(
        tier: Int,
        appearance: String = "light",
        seenWelcome: Bool = true,
        keepsState: Bool = false,
        route: String? = nil
    ) throws {
        let name = Self.tiers[tier]
        try XCTSkipIf(tier > Self.system, "\(name) does not run on this Mac")
        let app = XCUIApplication()
        app.launchArguments = ["-ApplePersistenceIgnoreState", "YES"]
        if seenWelcome {
            app.launchArguments += ["-HasSeenWelcome", "YES"]
        }
        app.launchEnvironment["FORT_FIXTURES"] = "1"
        app.launchEnvironment["FORT_APPEARANCE"] = appearance
        app.launchEnvironment["FORT_TIER"] = tier < Self.system ? name : nil
        app.launchEnvironment["FORT_KEEP_STATE"] = keepsState ? "1" : nil
        app.launchEnvironment["FORT_ROUTE"] = route
        app.launch()
        self.app = app
        XCTAssertTrue(app.windows.firstMatch.waitForExistence(timeout: 15))
    }

    private func element(_ id: String) -> XCUIElement {
        app.windows.firstMatch.descendants(matching: .any)[id].firstMatch
    }

    private func waitForTitle(_ title: String, file: StaticString = #filePath, line: UInt = #line) {
        let matches = wait { self.app.windows.firstMatch.title == title }
        XCTAssertTrue(matches, "\(app.windows.firstMatch.title) is not \(title)", file: file, line: line)
    }

    private func waitForWindows(_ count: Int, file: StaticString = #filePath, line: UInt = #line) {
        let matches = wait { self.app.windows.count == count }
        XCTAssertTrue(matches, "\(app.windows.count) windows, not \(count)", file: file, line: line)
    }

    private func wait(until condition: () -> Bool) -> Bool {
        let end = Date(timeIntervalSinceNow: 5)
        while Date() < end {
            if condition() {
                return true
            }
            RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.05))
        }
        return condition()
    }

    private func text(of element: XCUIElement) -> String {
        (element.value as? String) ?? element.label
    }

    private func audit() throws {
        guard #available(macOS 14, *) else { return }
        let title = app.windows.firstMatch.title
        let sheet = app.sheets.firstMatch
        let front = sheet.exists ? sheet : nil
        try app.performAccessibilityAudit { issue in
            if Self.belongsToSystem(issue, windowTitle: title) || Self.isDimmed(issue, behind: front)
                || Self.hasEnoughContrast(issue) {
                return true
            }
            let element = issue.element.map { "\($0.debugDescription.prefix(600))" } ?? "no element"
            print("AUDIT \(issue.compactDescription): \(issue.detailedDescription) \(element)")
            return false
        }
    }

    @available(macOS 14, *)
    private static func isDimmed(_ issue: XCUIAccessibilityAuditIssue, behind sheet: XCUIElement?) -> Bool {
        guard issue.auditType == .contrast, let sheet = sheet, let element = issue.element else { return false }
        let inSheet = sheet.descendants(matching: element.elementType).allElementsBoundByIndex
        return !inSheet.contains { $0.identifier == element.identifier && $0.frame == element.frame }
    }

    @available(macOS 14, *)
    private static func hasEnoughContrast(_ issue: XCUIAccessibilityAuditIssue) -> Bool {
        guard issue.auditType == .contrast, let element = issue.element,
              let picture = NSBitmapImageRep(data: element.screenshot().pngRepresentation)
        else { return false }
        var luminances: [Double] = []
        for y in 0..<picture.pixelsHigh {
            for x in 0..<picture.pixelsWide {
                guard let color = picture.colorAt(x: x, y: y)?.usingColorSpace(.sRGB) else { continue }
                luminances.append(luminance(of: color))
            }
        }
        guard luminances.count > 100 else { return false }
        let background = luminances.sorted()[luminances.count / 2]
        let ratios = luminances.map { (max($0, background) + 0.05) / (min($0, background) + 0.05) }
        return ratios.sorted(by: >)[20] >= 4.5
    }

    private static func luminance(of color: NSColor) -> Double {
        let parts = [color.redComponent, color.greenComponent, color.blueComponent].map { part -> Double in
            let value = Double(part)
            return value <= 0.03928 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * parts[0] + 0.7152 * parts[1] + 0.0722 * parts[2]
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
