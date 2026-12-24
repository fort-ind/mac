import Foundation

enum Timeline: String, CaseIterable, Codable, Sendable {
    case home
    case following
    case local
    case social
    case global
}

enum PeopleKind: String, CaseIterable, Codable, Sendable {
    case followers
    case following
}

enum SidebarItem: Hashable, Codable, Sendable {
    case home
    case games
    case timeline(Timeline)
    case notifications
    case list(String)
    case antenna(String)
    case scheduled
    case profile

    init?(code: String) {
        let parts = code.split(separator: ":", maxSplits: 1).map(String.init)
        switch (parts.first, parts.dropFirst().first) {
        case ("home", nil): self = .home
        case ("games", nil): self = .games
        case ("notifications", nil): self = .notifications
        case ("scheduled", nil): self = .scheduled
        case ("profile", nil): self = .profile
        case ("timeline", let name?):
            guard let timeline = Timeline(rawValue: name) else { return nil }
            self = .timeline(timeline)
        case ("list", let id?): self = .list(id)
        case ("antenna", let id?): self = .antenna(id)
        default: return nil
        }
    }

    var code: String {
        switch self {
        case .home: return "home"
        case .games: return "games"
        case .timeline(let timeline): return "timeline:\(timeline.rawValue)"
        case .notifications: return "notifications"
        case .list(let id): return "list:\(id)"
        case .antenna(let id): return "antenna:\(id)"
        case .scheduled: return "scheduled"
        case .profile: return "profile"
        }
    }

    var titleKey: String {
        switch self {
        case .timeline(let timeline): return "sidebar.timeline.\(timeline.rawValue)"
        case .list: return "sidebar.list"
        case .antenna: return "sidebar.antenna"
        default: return "sidebar.\(code)"
        }
    }

    var symbol: Symbol {
        switch self {
        case .home: return .home
        case .games: return .games
        case .timeline(.home): return .forYou
        case .timeline(.following): return .following
        case .timeline(.local): return .local
        case .timeline(.social): return .social
        case .timeline(.global): return .global
        case .notifications: return .notifications
        case .list: return .list
        case .antenna: return .antenna
        case .scheduled: return .scheduled
        case .profile: return .profile
        }
    }
}

enum Route: Hashable, Codable, Sendable {
    case note(String)
    case user(String)
    case tag(String)
    case people(userID: String, kind: PeopleKind)
    case search(String)
    case announcements

    init?(code: String) {
        let parts = code.split(separator: ":", maxSplits: 1).map(String.init)
        switch (parts.first, parts.dropFirst().first) {
        case ("note", let id?): self = .note(id)
        case ("user", let id?): self = .user(id)
        case ("tag", let name?): self = .tag(name)
        case ("search", let query?): self = .search(query)
        case ("announcements", nil): self = .announcements
        case ("people", let rest?):
            let pair = rest.split(separator: ":", maxSplits: 1).map(String.init)
            guard pair.count == 2, let kind = PeopleKind(rawValue: pair[0]) else { return nil }
            self = .people(userID: pair[1], kind: kind)
        default: return nil
        }
    }

    var code: String {
        switch self {
        case .note(let id): return "note:\(id)"
        case .user(let id): return "user:\(id)"
        case .tag(let name): return "tag:\(name)"
        case .people(let userID, let kind): return "people:\(kind.rawValue):\(userID)"
        case .search(let query): return "search:\(query)"
        case .announcements: return "announcements"
        }
    }

    var titleKey: String {
        switch self {
        case .note: return "route.note"
        case .user: return "route.user"
        case .tag: return "route.tag"
        case .people(_, let kind): return "route.people.\(kind.rawValue)"
        case .search: return "route.search"
        case .announcements: return "route.announcements"
        }
    }

    var symbol: Symbol {
        switch self {
        case .note: return .thread
        case .user: return .profile
        case .tag: return .tag
        case .people: return .following
        case .search: return .search
        case .announcements: return .announcements
        }
    }

    var opensInWindow: Bool {
        switch self {
        case .note, .user: return true
        case .tag, .people, .search, .announcements: return false
        }
    }
}

enum Place: Hashable, Sendable {
    case section(SidebarItem)
    case route(Route)

    init?(code: String) {
        if let item = SidebarItem(code: code) {
            self = .section(item)
        } else if let route = Route(code: code) {
            self = .route(route)
        } else {
            return nil
        }
    }

    var code: String {
        switch self {
        case .section(let item): return item.code
        case .route(let route): return route.code
        }
    }

    var title: String {
        switch self {
        case .section(let item): return Strings.text(item.titleKey)
        case .route(.tag(let name)): return Strings.text(Route.tag(name).titleKey, name)
        case .route(let route): return Strings.text(route.titleKey)
        }
    }

    var symbol: Symbol {
        switch self {
        case .section(let item): return item.symbol
        case .route(let route): return route.symbol
        }
    }
}

struct SidebarSection: Identifiable, Sendable {
    let id: String
    let titleKey: String?
    let items: [SidebarItem]

    static let all = [
        SidebarSection(id: "main", titleKey: nil, items: [.home, .games]),
        SidebarSection(
            id: "social",
            titleKey: "sidebar.section.social",
            items: Timeline.allCases.map(SidebarItem.timeline) + [.notifications]
        ),
        SidebarSection(id: "you", titleKey: "sidebar.section.you", items: [.scheduled, .profile])
    ]
}
