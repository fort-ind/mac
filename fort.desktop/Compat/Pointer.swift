import AppKit
import SwiftUI

enum FortPointer: Sendable {
    case link
    case columnResize

    @available(macOS 15, *)
    var style: PointerStyle {
        switch self {
        case .link: return .link
        case .columnResize: return .columnResize
        }
    }

    var cursor: NSCursor {
        switch self {
        case .link: return .pointingHand
        case .columnResize: return .resizeLeftRight
        }
    }
}

extension View {
    @ViewBuilder
    func fortPointer(_ pointer: FortPointer) -> some View {
        if #available(macOS 15, *), Tier.allowsSequoia(.pointers) {
            pointerStyle(pointer.style)
        } else {
            overlay(CursorArea(cursor: pointer.cursor))
        }
    }
}

private struct CursorArea: NSViewRepresentable {
    let cursor: NSCursor

    func makeNSView(context: Context) -> NSView {
        CursorView(cursor: cursor)
    }

    func updateNSView(_ view: NSView, context: Context) {}

    private final class CursorView: NSView {
        private let cursor: NSCursor

        init(cursor: NSCursor) {
            self.cursor = cursor
            super.init(frame: .zero)
            addTrackingArea(NSTrackingArea(
                rect: .zero,
                options: [.cursorUpdate, .activeInKeyWindow, .inVisibleRect],
                owner: self
            ))
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) {
            nil
        }

        override func hitTest(_ point: NSPoint) -> NSView? {
            nil
        }

        override func cursorUpdate(with event: NSEvent) {
            cursor.set()
        }
    }
}
