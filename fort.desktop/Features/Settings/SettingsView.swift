import SwiftUI

enum SettingsTab: String, CaseIterable, Identifiable, Sendable {
    case general
    case account
    case privacy
    case notifications
    case storage

    var id: Self { self }

    var titleKey: String { "settings.\(rawValue)" }

    var symbol: Symbol {
        switch self {
        case .general: return .general
        case .account: return .profile
        case .privacy: return .privacy
        case .notifications: return .notifications
        case .storage: return .storage
        }
    }
}

struct SettingsView: View {
    @State private var tab = SettingsTab.general

    var body: some View {
        TabView(selection: $tab) {
            ForEach(SettingsTab.allCases) { tab in
                Text("settings.empty")
                    .frame(maxWidth: .infinity)
                    .padding(20)
                    .tabItem { Label(LocalizedStringKey(tab.titleKey), symbol: tab.symbol) }
                    .tag(tab)
            }
        }
        .frame(width: 560, height: 160)
    }
}
