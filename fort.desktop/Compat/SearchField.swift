import AppKit
import SwiftUI

struct SearchField: NSViewRepresentable {
    @Binding var text: String
    let prompt: String

    func makeCoordinator() -> Coordinator {
        Coordinator(text: $text)
    }

    func makeNSView(context: Context) -> NSSearchField {
        let field = NSSearchField()
        field.placeholderString = prompt
        field.delegate = context.coordinator
        field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return field
    }

    func updateNSView(_ field: NSSearchField, context: Context) {
        context.coordinator.text = $text
        if field.stringValue != text {
            field.stringValue = text
        }
    }

    @MainActor
    final class Coordinator: NSObject, NSSearchFieldDelegate {
        var text: Binding<String>

        init(text: Binding<String>) {
            self.text = text
        }

        func controlTextDidChange(_ notification: Notification) {
            guard let field = notification.object as? NSSearchField else { return }
            text.wrappedValue = field.stringValue
        }
    }
}

@MainActor
enum SearchFocus {
    static let width: CGFloat = 200

    static func limitWidth(in window: NSWindow) {
        for case let item as NSSearchToolbarItem in window.toolbar?.items ?? [] {
            item.preferredWidthForSearchField = width
            item.searchField.widthAnchor.constraint(lessThanOrEqualToConstant: width).isActive = true
        }
    }

    static func begin(in window: NSWindow) {
        let items = window.toolbar?.items ?? []
        if let item = items.lazy.compactMap({ $0 as? NSSearchToolbarItem }).first {
            item.beginSearchInteraction()
        } else if let field = items.lazy.compactMap({ $0.view?.firstDescendant(NSSearchField.self) }).first {
            window.makeFirstResponder(field)
        }
    }
}

extension NSView {
    func firstDescendant<T: NSView>(_ type: T.Type) -> T? {
        if let match = self as? T {
            return match
        }
        return subviews.lazy.compactMap { $0.firstDescendant(type) }.first
    }

    func firstAncestor<T: NSView>(_ type: T.Type) -> T? {
        sequence(first: self, next: \.superview).lazy.compactMap { $0 as? T }.first
    }
}
