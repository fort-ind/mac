import Foundation

enum SequoiaFeature: String, CaseIterable, Sendable {
    case windowPlacement
    case pointers
    case feedScroll
    case animatedText
    case translateInline
    case floatingPlayer
    case symbolMotion
    case audioMesh

    static let disabledKey = "DisabledSequoiaFeatures"

    static let disabled = disabled(in: .standard)

    static func disabled(in defaults: UserDefaults) -> Set<SequoiaFeature> {
        let names = defaults.stringArray(forKey: disabledKey) ?? []
        return Set(names.compactMap(SequoiaFeature.init(rawValue:)))
    }
}
