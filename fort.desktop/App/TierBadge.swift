#if DEBUG
import SwiftUI

struct TierBadge: View {
    private var text: String {
        let key = AppEnvironment.shared.options.usesFixtures ? "debug.tier.fixtures" : "debug.tier"
        return Strings.text(key, Tier.current.name, AppInfo.system)
    }

    var body: some View {
        Text(text)
            .font(.callout)
            .fortForeground(.primary)
            .padding(12)
            .accessibilityIdentifier("debug.tier")
    }
}
#endif
