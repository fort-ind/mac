import SwiftUI

@available(macOS 13, *)
struct ModernShell: View {
    @ObservedObject var router: Router
    @State private var query = ""
    @Environment(\.openWindow) private var openWindow
    @EnvironmentObject private var windows: WindowRegistry

    var body: some View {
        NavigationSplitView {
            Sidebar(router: router)
                .navigationSplitViewColumnWidth(min: 180, ideal: 200, max: 320)
        } detail: {
            NavigationStack(path: path) {
                page(router.base)
                    .navigationDestination(for: Route.self) { route in
                        page(.route(route))
                            .navigationBarBackButtonHidden()
                    }
            }
            .id(router.base)
        }
        .searchable(text: $query, placement: .toolbar, prompt: "search.prompt")
        .onAppear {
            windows.sceneOpener = WindowRegistry.SceneOpener(
                main: { [openWindow] in openWindow(id: SceneID.main) },
                detached: { [openWindow] route in openWindow(id: SceneID.preferredDetached, value: route) }
            )
        }
    }

    private func page(_ place: Place) -> some View {
        PlaceView(place: place)
            .toolbar {
                if router.canGoBack || router.canGoForward {
                    ToolbarItemGroup(placement: .navigation) {
                        HistoryButtons(router: router)
                    }
                }
                ToolbarItem(placement: .primaryAction) {
                    NewNoteButton()
                }
            }
    }

    private var path: Binding<[Route]> {
        Binding { router.path } set: { router.setPath($0) }
    }
}
