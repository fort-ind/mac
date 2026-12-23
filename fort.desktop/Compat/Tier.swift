import Foundation

enum Tier: Int, CaseIterable, Comparable, Sendable {
    case bigsur
    case middle
    case sequoia

    static let current = resolve(system: system, requested: requested)

    static var allowsModernShell: Bool { current >= .middle }

    static var allowsSequoia: Bool { current == .sequoia }

    static func allowsSequoia(_ feature: SequoiaFeature) -> Bool {
        allowsSequoia && !SequoiaFeature.disabled.contains(feature)
    }

    static func resolve(system: Tier, requested: String?) -> Tier {
        guard let tier = allCases.first(where: { $0.name == requested }) else { return system }
        return min(system, tier)
    }

    static func < (left: Tier, right: Tier) -> Bool {
        left.rawValue < right.rawValue
    }

    var name: String {
        switch self {
        case .bigsur: return "bigsur"
        case .middle: return "middle"
        case .sequoia: return "sequoia"
        }
    }

    static var system: Tier {
        if #available(macOS 15, *) {
            return .sequoia
        } else if #available(macOS 13, *) {
            return .middle
        } else {
            return .bigsur
        }
    }

    private static var requested: String? {
        #if DEBUG
        ProcessInfo.processInfo.environment["FORT_TIER"]
        #else
        nil
        #endif
    }
}
