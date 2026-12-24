import SwiftUI

struct MainWindow: View {
    @EnvironmentObject private var preferences: Preferences
    @EnvironmentObject private var windows: WindowRegistry
    @StateObject private var router = AppEnvironment.shared.windows.makeRouter()
    @StateObject private var sidebar = SidebarLink()

    var body: some View {
        shell
            .frame(
                minWidth: WindowPlacer.minimumSize.width,
                idealWidth: WindowPlacer.mainSize.width,
                maxWidth: .infinity,
                minHeight: WindowPlacer.minimumSize.height,
                idealHeight: WindowPlacer.mainSize.height,
                maxHeight: .infinity
            )
            .environmentObject(router)
            .background(WindowAccessor { window in
                windows.attach(window, router: router, kind: .main, sidebar: sidebar)
                offerWelcome()
                DispatchQueue.main.async {
                    sidebar.connect(window)
                    SearchFocus.limitWidth(in: window)
                }
            })
            .background(GeometryReader { proxy in
                let isNarrow = proxy.size.width < SidebarLink.inlineMinimum
                Color.clear
                    .onAppear { sidebar.widthChanged(isNarrow) }
                    .onChange(of: isNarrow, perform: sidebar.widthChanged)
            })
            .sheet(isPresented: $router.showsWelcome) {
                WelcomeSheet { router.showsWelcome = false }
            }
    }

    @ViewBuilder
    private var shell: some View {
        if #available(macOS 13, *), Tier.allowsModernShell {
            ModernShell(router: router)
        } else {
            LegacyShell(router: router, sidebar: sidebar)
        }
    }

    private func offerWelcome() {
        guard !preferences.hasSeenWelcome else { return }
        preferences.hasSeenWelcome = true
        DispatchQueue.main.async { router.showsWelcome = true }
    }
}

extension View {
    func fortEnvironment() -> some View {
        environmentObject(AppEnvironment.shared.preferences)
            .environmentObject(AppEnvironment.shared.windows)
    }
}
