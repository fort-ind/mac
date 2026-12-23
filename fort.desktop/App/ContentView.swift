import SwiftUI

enum Page: String, CaseIterable, Identifiable {
    case home
    case games
    case me
    case social
    case chat

    var id: Self { self }

    var titleKey: String { "page.\(rawValue)" }

    var title: LocalizedStringKey { LocalizedStringKey(titleKey) }

    var symbol: Symbol {
        switch self {
        case .home: return .home
        case .games: return .games
        case .me: return .profile
        case .social: return .social
        case .chat: return .chat
        }
    }
}

struct ContentView: View {
    @State private var selection: Page? = .home

    var body: some View {
        if #available(macOS 13, *), Tier.allowsModernShell {
            NavigationSplitView {
                sidebar
            } detail: {
                detail
            }
        } else {
            NavigationView {
                sidebar
                detail
            }
        }
    }

    private var sidebar: some View {
        List(Page.allCases, selection: $selection) { page in
            Label(page.title, symbol: page.symbol)
                .accessibilityIdentifier("sidebar.\(page.rawValue)")
        }
        .listStyle(SidebarListStyle())
        .frame(minWidth: 180)
    }

    @ViewBuilder
    private var detail: some View {
        if let selection = selection {
            page
                .navigationTitle(selection.title)
        } else {
            page
        }
    }

    private var page: some View {
        Color.clear
            .frame(minWidth: 400, minHeight: 300)
            .fortOverlay(alignment: .bottomTrailing) {
                #if DEBUG
                TierBadge()
                #endif
            }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
