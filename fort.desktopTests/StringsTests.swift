import Foundation
import Testing
@testable import fort_desktop

struct StringsTests {
    @Test(arguments: SettingsTab.allCases)
    func settingsTitlesExist(tab: SettingsTab) {
        #expect(Strings.text(tab.titleKey) != tab.titleKey)
    }

    @Test(arguments: SidebarSection.all.compactMap(\.titleKey))
    func sectionTitlesExist(key: String) {
        #expect(Strings.text(key) != key)
    }

    @Test(arguments: ["common.cancel", "debug.tier", "debug.tier.fixtures", "debug.sample.note", "debug.sample.user"])
    func keysExist(key: String) {
        #expect(Strings.text(key) != key)
    }

    @Test func argumentsAreFilledIn() {
        #expect(Strings.text("debug.tier", "bigsur", "11.0.0") == "Tier: bigsur · macOS 11.0.0")
    }
}
