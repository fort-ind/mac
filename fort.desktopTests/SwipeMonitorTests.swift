import Testing
@testable import fort_desktop

@MainActor
struct SwipeMonitorTests {
    @Test func rightIsBackAndLeftIsForward() {
        #expect(SwipeMonitor.direction(amount: 0.4) == .back)
        #expect(SwipeMonitor.direction(amount: -1) == .forward)
        #expect(SwipeMonitor.direction(amount: 0) == nil)
    }

    @Test func onlySidewaysScrollingCounts() {
        #expect(SwipeMonitor.isSideways(x: -4, y: 1))
        #expect(!SwipeMonitor.isSideways(x: 2, y: 9))
        #expect(!SwipeMonitor.isSideways(x: 3, y: 3))
        #expect(!SwipeMonitor.isSideways(x: 0, y: 0))
    }
}
