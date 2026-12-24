import Testing
@testable import fort_desktop

struct PlaceTests {
    static let items: [SidebarItem] = SidebarSection.all.flatMap(\.items) + [.list("a1"), .antenna("b:2")]
    static let routes: [Route] = [
        .note("a1"), .user("b2"), .tag("mac:os"), .search("two words: yes"), .announcements,
        .people(userID: "u:1", kind: .followers), .people(userID: "u1", kind: .following)
    ]
    static let places = items.map(Place.section) + routes.map(Place.route)

    @Test(arguments: places)
    func codeRoundTrip(place: Place) {
        #expect(Place(code: place.code) == place)
    }

    @Test(arguments: ["", ":", "home:1", "timeline", "timeline:nope", "note", "note:", "people:u1", "people:nope:u1", "chat"])
    func badCodesAreRefused(code: String) {
        #expect(Place(code: code) == nil)
    }

    @Test(arguments: places)
    func titlesExist(place: Place) {
        #expect(!place.title.isEmpty)
        #expect(!place.title.contains("sidebar.") && !place.title.contains("route."))
    }

    @Test func tagTitleHasTheName() {
        #expect(Place.route(.tag("macos")).title == "#macos")
    }

    @Test func sidebarOrder() {
        let codes = SidebarSection.all.map { $0.items.map(\.code) }
        #expect(codes == [
            ["home", "games"],
            ["timeline:home", "timeline:following", "timeline:local", "timeline:social", "timeline:global", "notifications"],
            ["scheduled", "profile"]
        ])
        #expect(Strings.text(SidebarItem.timeline(.home).titleKey) == "For You")
    }
}
