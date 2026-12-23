import SwiftUI

enum Symbol: String, CaseIterable, Sendable {
    case home = "house"
    case games = "gamecontroller"
    case profile = "person.crop.circle"
    case social = "circle.grid.cross"
    case chat = "bubble.left.and.bubble.right"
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
