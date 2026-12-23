import SwiftUI

@main
@MainActor
enum Launcher {
    static func main() {
        if #available(macOS 13, *), Tier.allowsModernShell {
            ModernApp.main()
        } else {
            LegacyApp.main()
        }
    }
}
