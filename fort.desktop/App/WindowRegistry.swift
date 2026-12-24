import AppKit
import Combine
import SwiftUI

struct MenuState: Equatable {
    var canGoBack = false
    var canGoForward = false
    var canSearch = false
    var canToggleSidebar = false
    var isSidebarHidden = false
    var detachable: Route?
}

@MainActor
final class WindowRegistry: NSObject, ObservableObject {
    enum Kind: Equatable {
        case main
        case detached(Route)
    }

    struct SceneOpener {
        let main: @MainActor () -> Void
        let detached: @MainActor (Route) -> Void
    }

    private final class Entry {
        weak var window: NSWindow?
        let router: Router
        let kind: Kind
        let sidebar: SidebarLink?
        var changes: Set<AnyCancellable> = []

        init(window: NSWindow, router: Router, kind: Kind, sidebar: SidebarLink?) {
            self.window = window
            self.router = router
            self.kind = kind
            self.sidebar = sidebar
        }
    }

    @Published private(set) var menu = MenuState()

    var sceneOpener: SceneOpener?

    private var parentFrame: NSRect?
    private var swipes: SwipeMonitor?

    private let preferences: Preferences
    private var startPlace: Place?
    private var entries: [Entry] = []
    private var ownedWindows: [NSWindow] = []

    init(preferences: Preferences, startPlace: Place? = nil) {
        self.preferences = preferences
        self.startPlace = startPlace
        super.init()
        let center = NotificationCenter.default
        for name in [NSWindow.didBecomeKeyNotification, NSWindow.didResignKeyNotification] {
            center.addObserver(self, selector: #selector(keyWindowChanged), name: name, object: nil)
        }
        center.addObserver(self, selector: #selector(windowClosed), name: NSWindow.willCloseNotification, object: nil)
    }

    func makeRouter() -> Router {
        defer { startPlace = nil }
        return Router(start: startPlace ?? .section(preferences.section))
    }

    func attach(_ window: NSWindow, router: Router, kind: Kind, sidebar: SidebarLink? = nil) {
        guard entry(for: window)?.router !== router else { return }
        entries.removeAll { $0.window == nil || $0.window === window }
        let entry = Entry(window: window, router: router, kind: kind, sidebar: sidebar)
        router.objectWillChange
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in self?.routerChanged(router) }
            .store(in: &entry.changes)
        sidebar?.$isHidden
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.refreshMenu() }
            .store(in: &entry.changes)
        entries.append(entry)
        refreshMenu()
    }

    func show(_ item: SidebarItem) {
        guard let entry = mainEntry else {
            preferences.section = item
            openMainWindow()
            return
        }
        entry.router.select(item)
        bringForward(entry)
    }

    func back() {
        keyEntry?.router.back()
    }

    func forward() {
        keyEntry?.router.forward()
    }

    func toggleSidebar() {
        keyEntry?.sidebar?.toggle()
    }

    func focusSearch() {
        guard let window = keyEntry?.window else { return }
        SearchFocus.begin(in: window)
    }

    func showWelcome() {
        guard let entry = mainEntry else {
            preferences.hasSeenWelcome = false
            openMainWindow()
            return
        }
        bringForward(entry)
        entry.router.showsWelcome = true
    }

    func openMainWindow() {
        if #available(macOS 13, *), Tier.allowsModernShell {
            if let sceneOpener = sceneOpener {
                sceneOpener.main()
            } else {
                AppLog.error("No scene opener for a main window")
            }
        } else {
            openLegacyMainWindow()
        }
        NSApp.activate(ignoringOtherApps: true)
    }

    func openDetachedWindow(_ route: Route) {
        if let entry = entries.first(where: { $0.kind == .detached(route) && $0.window != nil }) {
            bringForward(entry)
            return
        }
        parentFrame = keyEntry?.window?.frame ?? mainEntry?.window?.frame
        if #available(macOS 13, *), Tier.allowsModernShell {
            sceneOpener?.detached(route)
        } else {
            openLegacyDetachedWindow(route)
        }
    }

    func openDetachable() {
        guard let route = menu.detachable else { return }
        openDetachedWindow(route)
    }

    func reopen() -> Bool {
        if entries.contains(where: { $0.window?.isMiniaturized == true }) {
            return true
        }
        if #available(macOS 13, *), Tier.allowsModernShell, sceneOpener == nil {
            return true
        }
        openMainWindow()
        return false
    }

    func placeBesideParent(_ window: NSWindow) {
        if #available(macOS 15, *), Tier.allowsSequoia(.windowPlacement) { return }
        guard let parent = parentFrame, let area = Self.screen(of: parent)?.visibleFrame else { return }
        window.setFrame(WindowPlacer.beside(parent, size: WindowPlacer.detachedSize, within: area), display: false)
    }

    @available(macOS 15, *)
    func placementBesideParent(on display: DisplayProxy) -> WindowPlacement {
        guard let parent = parentFrame, let height = NSScreen.screens.first?.frame.height else {
            return WindowPlacement(size: WindowPlacer.detachedSize)
        }
        let flipped = CGRect(x: parent.minX, y: height - parent.maxY, width: parent.width, height: parent.height)
        guard display.bounds.intersects(flipped) else {
            return WindowPlacement(size: WindowPlacer.detachedSize)
        }
        let frame = WindowPlacer.beside(flipped, size: WindowPlacer.detachedSize, within: display.visibleRect)
        return WindowPlacement(frame.origin, size: frame.size)
    }

    func startSwipes() {
        let monitor = SwipeMonitor { [weak self] window, direction in
            guard let router = self?.entry(for: window)?.router else { return false }
            return direction == .back ? router.canGoBack : router.canGoForward
        } action: { [weak self] window, direction in
            guard let router = self?.entry(for: window)?.router else { return }
            direction == .back ? router.back() : router.forward()
        }
        monitor.start()
        swipes = monitor
    }

    private static func screen(of frame: NSRect) -> NSScreen? {
        NSScreen.screens.max { left, right in
            area(left.frame.intersection(frame)) < area(right.frame.intersection(frame))
        }
    }

    private static func area(_ rect: NSRect) -> CGFloat {
        rect.isNull ? 0 : rect.width * rect.height
    }

    private func openLegacyMainWindow() {
        let window = makeWindow(size: WindowPlacer.mainSize) { MainWindow() }
        window.minSize = WindowPlacer.minimumSize
        if let parent = mainEntry?.window {
            let corner = NSPoint(x: parent.frame.minX, y: parent.frame.maxY)
            window.setFrame(parent.frame, display: false)
            window.setFrameTopLeftPoint(window.cascadeTopLeft(from: corner))
        } else if !window.setFrameUsingName(Self.legacyFrameName) {
            window.center()
        }
        window.setFrameAutosaveName(Self.legacyFrameName)
        window.makeKeyAndOrderFront(nil)
    }

    private func openLegacyDetachedWindow(_ route: Route) {
        let window = makeWindow(size: WindowPlacer.detachedSize) { DetachedWindow(route: route) }
        window.makeKeyAndOrderFront(nil)
    }

    private func makeWindow<Content: View>(size: CGSize, @ViewBuilder content: () -> Content) -> NSWindow {
        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        window.isReleasedWhenClosed = false
        window.isRestorable = false
        window.toolbarStyle = .unified
        window.contentViewController = NSHostingController(rootView: content().fortEnvironment())
        window.setContentSize(size)
        ownedWindows.append(window)
        return window
    }

    private static let legacyFrameName = "MainWindow"

    private var keyEntry: Entry? {
        NSApp.keyWindow.flatMap(entry(for:))
    }

    private var mainEntry: Entry? {
        let main = entries.filter { $0.kind == .main && $0.window != nil }
        let front = NSApp.orderedWindows.lazy.compactMap { window in main.first { $0.window === window } }.first
        return front ?? main.last
    }

    private func entry(for window: NSWindow) -> Entry? {
        entries.first { $0.window === window }
    }

    private func bringForward(_ entry: Entry) {
        guard let window = entry.window else { return }
        if window.isMiniaturized {
            window.deminiaturize(nil)
        }
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    private func routerChanged(_ router: Router) {
        if let item = router.selection, preferences.section != item {
            preferences.section = item
        }
        refreshMenu()
    }

    @objc private func keyWindowChanged(_ notification: Notification) {
        DispatchQueue.main.async { [weak self] in self?.refreshMenu() }
    }

    @objc private func windowClosed(_ notification: Notification) {
        guard let window = notification.object as? NSWindow else { return }
        entries.removeAll { $0.window == nil || $0.window === window }
        ownedWindows.removeAll { $0 === window }
        DispatchQueue.main.async { [weak self] in self?.refreshMenu() }
    }

    private func refreshMenu() {
        var state = MenuState()
        if let entry = keyEntry {
            state.canGoBack = entry.router.canGoBack
            state.canGoForward = entry.router.canGoForward
            state.canSearch = entry.kind == .main
            state.canToggleSidebar = entry.sidebar != nil
            state.isSidebarHidden = entry.sidebar?.isHidden ?? false
            if case .route(let route) = entry.router.place, route.opensInWindow, entry.kind != .detached(route) {
                state.detachable = route
            }
        }
        if state != menu {
            menu = state
        }
    }
}
