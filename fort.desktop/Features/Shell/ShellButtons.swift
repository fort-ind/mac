import SwiftUI

struct HistoryButtons: View {
    @ObservedObject var router: Router

    var body: some View {
        Button(action: router.back) {
            Label("go.back", symbol: .back)
        }
        .help("go.back")
        .disabled(!router.canGoBack)
        .accessibilityIdentifier("toolbar.back")
        Button(action: router.forward) {
            Label("go.forward", symbol: .forward)
        }
        .help("go.forward")
        .disabled(!router.canGoForward)
        .accessibilityIdentifier("toolbar.forward")
    }
}

struct NewNoteButton: View {
    var body: some View {
        Button {} label: {
            Label("toolbar.newNote", symbol: .newNote)
        }
        .help("toolbar.newNote")
        .disabled(true)
        .accessibilityIdentifier("toolbar.newNote")
    }
}

struct SidebarButton: View {
    @ObservedObject var sidebar: SidebarLink

    private var title: LocalizedStringKey {
        sidebar.isHidden ? "menu.view.showSidebar" : "menu.view.hideSidebar"
    }

    var body: some View {
        Button(action: sidebar.toggle) {
            Label(title, symbol: .sidebar)
        }
        .help(title)
        .accessibilityIdentifier("toolbar.sidebar")
    }
}
