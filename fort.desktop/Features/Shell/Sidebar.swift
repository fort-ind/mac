import SwiftUI

struct Sidebar: View {
    @ObservedObject var router: Router

    var body: some View {
        List(selection: selection) {
            ForEach(SidebarSection.all) { section in
                if let titleKey = section.titleKey {
                    Section(header: Text(LocalizedStringKey(titleKey))) {
                        rows(section.items)
                    }
                } else {
                    rows(section.items)
                }
            }
        }
        .listStyle(SidebarListStyle())
        .background(SidebarReselect {
            if let item = router.selection {
                router.select(item)
            }
        })
    }

    private var selection: Binding<SidebarItem?> {
        Binding {
            router.selection
        } set: { item in
            if let item = item, item != router.selection {
                router.select(item)
            }
        }
    }

    private func rows(_ items: [SidebarItem]) -> some View {
        ForEach(items, id: \.self) { item in
            Label(LocalizedStringKey(item.titleKey), symbol: item.symbol)
                .accessibilityIdentifier("sidebar.\(item.code)")
                .tag(item)
        }
    }
}
