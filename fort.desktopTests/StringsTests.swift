import Foundation
import Testing
@testable import fort_desktop

struct StringsTests {
    @Test(arguments: Page.allCases)
    func pageTitlesExist(page: Page) {
        #expect(Strings.text(page.titleKey) != page.titleKey)
    }

    @Test(arguments: ["common.cancel", "debug.tier", "debug.tier.fixtures", "menu.social"])
    func keysExist(key: String) {
        #expect(Strings.text(key) != key)
    }

    @Test func argumentsAreFilledIn() {
        #expect(Strings.text("debug.tier", "bigsur", "11.0.0") == "Tier: bigsur · macOS 11.0.0")
    }
}
