import AppKit

@MainActor
final class DockMenu: NSObject {
    static let items: [SidebarItem] = [.home, .games, .notifications]

    private let windows: WindowRegistry

    init(windows: WindowRegistry) {
        self.windows = windows
    }

    func make() -> NSMenu {
        let menu = NSMenu()
        menu.autoenablesItems = false
        let note = NSMenuItem(title: Strings.text("menu.file.newNote"), action: nil, keyEquivalent: "")
        note.isEnabled = false
        menu.addItem(note)
        menu.addItem(.separator())
        for item in Self.items {
            let entry = NSMenuItem(title: Strings.text(item.titleKey), action: #selector(open(_:)), keyEquivalent: "")
            entry.target = self
            entry.representedObject = item.code
            menu.addItem(entry)
        }
        return menu
    }

    @objc private func open(_ sender: NSMenuItem) {
        guard let code = sender.representedObject as? String, let item = SidebarItem(code: code) else { return }
        windows.show(item)
    }
}
