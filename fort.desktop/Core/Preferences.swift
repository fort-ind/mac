import AppKit
import Combine

enum Appearance: String, CaseIterable, Sendable {
    case system
    case light
    case dark

    var nsAppearance: NSAppearance? {
        switch self {
        case .system: return nil
        case .light: return NSAppearance(named: .aqua)
        case .dark: return NSAppearance(named: .darkAqua)
        }
    }
}

@MainActor
final class Preferences: ObservableObject {
    enum Key {
        static let appearance = "Appearance"
        static let section = "Section"
        static let textSize = "TextSize"
        static let hasSeenWelcome = "HasSeenWelcome"
    }

    @Published var appearance: Appearance {
        didSet { defaults.set(appearance.rawValue, forKey: Key.appearance) }
    }

    @Published var section: SidebarItem {
        didSet { defaults.set(section.code, forKey: Key.section) }
    }

    @Published var textSize: TextSize {
        didSet { defaults.set(textSize.step, forKey: Key.textSize) }
    }

    @Published var hasSeenWelcome: Bool {
        didSet { defaults.set(hasSeenWelcome, forKey: Key.hasSeenWelcome) }
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        section = defaults.string(forKey: Key.section).flatMap(SidebarItem.init(code:)) ?? .home
        textSize = TextSize(step: defaults.integer(forKey: Key.textSize))
        hasSeenWelcome = defaults.bool(forKey: Key.hasSeenWelcome)
        appearance = defaults.string(forKey: Key.appearance).flatMap(Appearance.init(rawValue:)) ?? .system
    }
}
