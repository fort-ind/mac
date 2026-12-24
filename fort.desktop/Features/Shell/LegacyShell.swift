import SwiftUI

struct LegacyShell: View {
    @ObservedObject var router: Router
    let sidebar: SidebarLink
    @State private var query = ""

    var body: some View {
        NavigationView {
            Sidebar(router: router)
                .frame(minWidth: 180, idealWidth: 200, maxWidth: 320)
                .toolbar {
                    ToolbarItem(placement: .automatic) {
                        SidebarButton(sidebar: sidebar)
                    }
                }
            PlaceView(place: router.place)
                .id(router.place)
                .toolbar {
                    ToolbarItemGroup(placement: .navigation) {
                        if router.canGoBack || router.canGoForward {
                            HistoryButtons(router: router)
                        }
                    }
                    ToolbarItem(placement: .primaryAction) {
                        NewNoteButton()
                    }
                    ToolbarItem(placement: .primaryAction) {
                        SearchField(text: $query, prompt: Strings.text("search.prompt"))
                            .frame(width: SearchFocus.width)
                    }
                }
        }
        .navigationViewStyle(DoubleColumnNavigationViewStyle())
    }
}
