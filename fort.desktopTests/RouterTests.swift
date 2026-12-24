import Testing
@testable import fort_desktop

@MainActor
struct RouterTests {
    private func router(_ item: SidebarItem = .home) -> Router {
        Router(start: .section(item))
    }

    @Test func pushBackForward() {
        let router = router()
        #expect(router.place == .section(.home))
        #expect(!router.canGoBack && !router.canGoForward)
        router.open(.note("1"))
        router.open(.user("2"))
        #expect(router.path == [.note("1"), .user("2")])
        router.back()
        #expect(router.place == .route(.note("1")))
        #expect(router.canGoForward)
        router.forward()
        #expect(router.place == .route(.user("2")))
        #expect(!router.canGoForward)
        router.back()
        router.back()
        router.back()
        #expect(router.place == .section(.home))
        router.forward()
        router.forward()
        router.forward()
        #expect(router.path == [.note("1"), .user("2")])
    }

    @Test func openingClearsForward() {
        let router = router()
        router.open(.note("1"))
        router.back()
        router.open(.note("2"))
        #expect(!router.canGoForward)
        #expect(router.path == [.note("2")])
    }

    @Test func sameRouteIsNotStacked() {
        let router = router()
        router.open(.note("1"))
        router.open(.note("1"))
        #expect(router.path == [.note("1")])
        router.open(.note("2"))
        router.open(.note("1"))
        #expect(router.path.count == 3)
    }

    @Test func detachedWindowDoesNotStackItsOwnPage() {
        let router = Router(base: .route(.note("1")))
        router.open(.note("1"))
        #expect(!router.canGoBack)
        #expect(router.selection == nil)
        router.open(.user("2"))
        router.back()
        #expect(router.place == .route(.note("1")))
    }

    @Test func pathIsCappedAndDropsOldest() {
        let router = router()
        for number in 1...25 {
            router.open(.note("\(number)"))
        }
        #expect(router.path.count == Router.pathLimit)
        #expect(router.path.first == .note("6"))
        #expect(router.path.last == .note("25"))
        router.setPath((1...30).map { .user("\($0)") })
        #expect(router.path.count == Router.pathLimit)
        #expect(router.path.last == .user("30"))
    }

    @Test func reselectGoesToRootThenScrollsUp() {
        let router = router()
        router.open(.note("1"))
        router.open(.note("2"))
        router.select(.home)
        #expect(router.place == .section(.home))
        #expect(router.scrollToTopRequests == 0)
        router.select(.home)
        #expect(router.scrollToTopRequests == 1)
        router.forward()
        #expect(router.place == .route(.note("1")))
        router.forward()
        #expect(router.place == .route(.note("2")))
    }

    @Test func sectionsKeepTheirOwnPaths() {
        let router = router()
        router.open(.note("1"))
        router.select(.games)
        #expect(router.place == .section(.games))
        #expect(!router.canGoBack)
        router.open(.user("2"))
        router.select(.home)
        #expect(router.place == .route(.note("1")))
        router.select(.games)
        #expect(router.place == .route(.user("2")))
    }

    @Test func pathFromTheStackIsUnderstood() {
        let router = router()
        router.setPath([.note("1"), .note("2"), .note("3")])
        #expect(!router.canGoForward)
        router.setPath([.note("1")])
        #expect(router.canGoForward)
        router.forward()
        #expect(router.path == [.note("1"), .note("2")])
        router.setPath([.user("9")])
        #expect(!router.canGoForward)
    }

    @Test func startsOnAPlace() {
        #expect(Router(start: .section(.profile)).selection == .profile)
        let router = Router(start: .route(.note("1")))
        #expect(router.selection == .home)
        #expect(router.path == [.note("1")])
    }
}
