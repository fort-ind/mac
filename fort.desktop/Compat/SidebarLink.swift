import AppKit
import Combine

@MainActor
final class SidebarLink: ObservableObject {
    static let width: CGFloat = 200
    static let inlineMinimum: CGFloat = 700

    @Published private(set) var isHidden = false

    private weak var controller: NSSplitViewController?
    private weak var window: NSWindow?
    private var collapse: NSKeyValueObservation?
    private var isHiddenByWidth = false
    private var isNarrow = false

    func connect(_ window: NSWindow) {
        guard controller == nil, let split = window.contentView?.firstDescendant(NSSplitView.self),
              let controller = split.delegate as? NSSplitViewController,
              let item = controller.splitViewItems.first
        else { return }
        self.window = window
        self.controller = controller
        isHidden = item.isCollapsed
        if !item.isCollapsed, !hasSavedWidth(split) {
            split.setPosition(Self.width, ofDividerAt: 0)
        }
        collapse = item.observe(\.isCollapsed) { [weak self] _, _ in
            MainActor.assumeIsolated { self?.collapseChanged() }
        }
        if isNarrow, item.isCollapsed {
            isHiddenByWidth = true
        }
        widthChanged(isNarrow)
        focus()
    }

    func toggle() {
        isHiddenByWidth = false
        controller?.toggleSidebar(nil)
    }

    func widthChanged(_ isNarrow: Bool) {
        self.isNarrow = isNarrow
        guard let item = item else { return }
        if isNarrow, !item.isCollapsed {
            item.animator().isCollapsed = true
            isHiddenByWidth = true
        } else if !isNarrow, isHiddenByWidth {
            item.animator().isCollapsed = false
            isHiddenByWidth = false
        }
    }

    private var item: NSSplitViewItem? {
        controller?.splitViewItems.first
    }

    private func focus() {
        guard let item = item, !item.isCollapsed,
              let list = item.viewController.view.firstDescendant(NSTableView.self)
        else { return }
        window?.makeFirstResponder(list)
    }

    private func collapseChanged() {
        guard let item = item else { return }
        if isHidden != item.isCollapsed {
            isHidden = item.isCollapsed
        }
        if item.isCollapsed, let focused = window?.firstResponder as? NSView,
           focused.isDescendant(of: item.viewController.view) {
            window?.makeFirstResponder(nil)
        }
    }

    private func hasSavedWidth(_ split: NSSplitView) -> Bool {
        guard let name = split.autosaveName else { return false }
        return UserDefaults.standard.object(forKey: "NSSplitView Subview Frames \(name)") != nil
    }
}
