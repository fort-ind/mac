enum SceneID {
    static let main = "main"
    static let detached = "detached"
    static let placedDetached = "detached.placed"

    static var preferredDetached: String {
        if #available(macOS 15, *), Tier.allowsSequoia(.windowPlacement) {
            return placedDetached
        } else {
            return detached
        }
    }
}
