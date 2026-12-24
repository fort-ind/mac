import Combine

@MainActor
final class Router: ObservableObject {
    static let pathLimit = 20

    struct Trail: Equatable {
        var path: [Route] = []
        var forward: [Route] = []
    }

    @Published private(set) var base: Place
    @Published private(set) var trails: [Place: Trail] = [:]
    @Published private(set) var scrollToTopRequests = 0
    @Published var showsWelcome = false

    init(base: Place, path: [Route] = []) {
        self.base = base
        trails[base] = Trail(path: path)
    }

    convenience init(start: Place) {
        switch start {
        case .section: self.init(base: start)
        case .route(let route): self.init(base: .section(.home), path: [route])
        }
    }

    var selection: SidebarItem? {
        guard case .section(let item) = base else { return nil }
        return item
    }

    var path: [Route] { trail.path }
    var canGoBack: Bool { !trail.path.isEmpty }
    var canGoForward: Bool { !trail.forward.isEmpty }
    var place: Place { trail.path.last.map(Place.route) ?? base }

    func select(_ item: SidebarItem) {
        guard item == selection else {
            base = .section(item)
            return
        }
        if canGoBack {
            setPath([])
        } else {
            scrollToTopRequests += 1
        }
    }

    func open(_ route: Route) {
        guard place != .route(route) else { return }
        var path = trail.path
        path.append(route)
        trail = Trail(path: Array(path.suffix(Self.pathLimit)))
    }

    func back() {
        guard canGoBack else { return }
        setPath(Array(trail.path.dropLast()))
    }

    func forward() {
        guard let route = trail.forward.last else { return }
        trail = Trail(path: trail.path + [route], forward: Array(trail.forward.dropLast()))
    }

    func setPath(_ path: [Route]) {
        let current = trail
        guard path != current.path else { return }
        if path.count < current.path.count, current.path.starts(with: path) {
            let popped = current.path[path.count...].reversed()
            trail = Trail(path: path, forward: current.forward + popped)
        } else {
            trail = Trail(path: Array(path.suffix(Self.pathLimit)))
        }
    }

    private var trail: Trail {
        get { trails[base] ?? Trail() }
        set { trails[base] = newValue }
    }
}
