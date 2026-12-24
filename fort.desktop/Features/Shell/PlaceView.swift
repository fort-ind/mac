import SwiftUI

struct PlaceView: View {
    let place: Place

    @EnvironmentObject private var preferences: Preferences

    var body: some View {
        VStack(spacing: 12) {
            Image(symbol: place.symbol)
                .font(.system(size: 40, weight: .light))
                .fortForeground(.secondary)
                .accessibilityHidden(true)
            Text(place.title)
                .font(.title2)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("place.title")
            Text("place.empty")
            Text("place.sample")
                .font(preferences.textSize.font(.body))
                .accessibilityIdentifier("place.sample")
            #if DEBUG
            SampleLinks()
            #endif
        }
        .multilineTextAlignment(.center)
        .padding(16)
        .frame(minWidth: 380, maxWidth: .infinity, minHeight: 300, maxHeight: .infinity)
        .background(Color(NSColor.textBackgroundColor))
        .fortOverlay(alignment: .bottomTrailing) {
            #if DEBUG
            TierBadge()
            #endif
        }
        .navigationTitle(place.title)
    }
}

#if DEBUG
private struct SampleLinks: View {
    @EnvironmentObject private var router: Router

    var body: some View {
        HStack(spacing: 16) {
            link("debug.sample.note", .note("sample-\(router.path.count + 1)"))
            link("debug.sample.user", .user("sample-\(router.path.count + 1)"))
        }
        .padding(.top, 8)
    }

    private func link(_ key: String, _ route: Route) -> some View {
        Button {
            router.open(route)
        } label: {
            Text(LocalizedStringKey(key))
        }
        .buttonStyle(LinkButtonStyle())
        .fortPointer(.link)
        .accessibilityIdentifier(key)
    }
}
#endif
