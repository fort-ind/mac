import SwiftUI

struct DetachedWindow: View {
    let route: Route

    @EnvironmentObject private var windows: WindowRegistry
    @StateObject private var router: Router

    init(route: Route) {
        self.route = route
        _router = StateObject(wrappedValue: Router(base: .route(route)))
    }

    var body: some View {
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
            }
            .environmentObject(router)
            .background(WindowAccessor { window in
                window.isRestorable = false
                windows.attach(window, router: router, kind: .detached(route))
                windows.placeBesideParent(window)
            })
    }
}
