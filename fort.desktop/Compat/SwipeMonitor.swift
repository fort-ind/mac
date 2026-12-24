import AppKit

@MainActor
final class SwipeMonitor {
    enum Direction {
        case back
        case forward
    }

    private let canSwipe: (NSWindow, Direction) -> Bool
    private let action: (NSWindow, Direction) -> Void
    private var monitor: Any?

    init(
        canSwipe: @escaping (NSWindow, Direction) -> Bool,
        action: @escaping (NSWindow, Direction) -> Void
    ) {
        self.canSwipe = canSwipe
        self.action = action
    }

    func start() {
        guard monitor == nil else { return }
        monitor = NSEvent.addLocalMonitorForEvents(matching: [.scrollWheel, .swipe]) { [weak self] event in
            let isHandled = MainActor.assumeIsolated { self?.handle(event) ?? false }
            return isHandled ? nil : event
        }
    }

    static func direction(amount: CGFloat) -> Direction? {
        guard amount != 0 else { return nil }
        return amount > 0 ? .back : .forward
    }

    static func isSideways(x: CGFloat, y: CGFloat) -> Bool {
        abs(x) > abs(y)
    }

    private func handle(_ event: NSEvent) -> Bool {
        guard let window = event.window else { return false }
        if event.type == .swipe {
            guard let direction = Self.direction(amount: event.deltaX), canSwipe(window, direction) else { return false }
            action(window, direction)
            return true
        }
        guard event.phase == .began, NSEvent.isSwipeTrackingFromScrollEventsEnabled,
              Self.isSideways(x: event.scrollingDeltaX, y: event.scrollingDeltaY),
              let direction = Self.direction(amount: event.scrollingDeltaX), canSwipe(window, direction),
              !scrollsSideways(at: event, in: window)
        else { return false }
        track(event, in: window)
        return true
    }

    private func track(_ event: NSEvent, in window: NSWindow) {
        let least: CGFloat = canSwipe(window, .forward) ? -1 : 0
        let most: CGFloat = canSwipe(window, .back) ? 1 : 0
        event.trackSwipeEvent(
            options: [.lockDirection, .clampGestureAmount],
            dampenAmountThresholdMin: least,
            max: most
        ) { [weak self, weak window] amount, phase, _, stop in
            guard phase == .ended || phase == .cancelled else { return }
            stop.pointee = true
            MainActor.assumeIsolated {
                guard phase == .ended, let self = self, let window = window,
                      let direction = Self.direction(amount: amount), self.canSwipe(window, direction)
                else { return }
                self.action(window, direction)
            }
        }
    }

    private func scrollsSideways(at event: NSEvent, in window: NSWindow) -> Bool {
        guard let content = window.contentView, let frame = content.superview else { return false }
        var view = content.hitTest(frame.convert(event.locationInWindow, from: nil))
        while let current = view {
            if let scroll = current as? NSScrollView, let document = scroll.documentView,
               document.frame.width > scroll.contentView.bounds.width + 1 {
                return true
            }
            view = current.superview
        }
        return false
    }
}
