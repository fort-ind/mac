import SwiftUI

enum Symbol: String, CaseIterable, Sendable {
    case home = "house"
    case games = "gamecontroller"
    case forYou = "sparkles"
    case following = "person.2"
    case local = "building.2"
    case social = "circle.grid.cross"
    case global = "globe"
    case notifications = "bell"
    case scheduled = "calendar.badge.clock"
    case profile = "person.crop.circle"
    case list = "list.bullet"
    case antenna = "antenna.radiowaves.left.and.right"
    case thread = "text.bubble"
    case tag = "number"
    case announcements = "megaphone"
    case back = "chevron.left"
    case forward = "chevron.right"
    case newNote = "square.and.pencil"
    case search = "magnifyingglass"
    case sidebar = "sidebar.left"
    case general = "gearshape"
    case privacy = "hand.raised"
    case storage = "internaldrive"
}

extension Image {
    init(symbol: Symbol) {
        self.init(systemName: symbol.rawValue)
    }
}

extension Label where Title == Text, Icon == Image {
    init(_ title: LocalizedStringKey, symbol: Symbol) {
        self.init(title, systemImage: symbol.rawValue)
    }
}
