import AppKit
import SwiftUI

struct SidebarReselect: NSViewRepresentable {
    let action: @MainActor () -> Void

    func makeNSView(context: Context) -> NSView {
        ReselectView()
    }

    func updateNSView(_ view: NSView, context: Context) {
        (view as? ReselectView)?.action = action
    }

    static func dismantleNSView(_ view: NSView, coordinator: ()) {
        (view as? ReselectView)?.stop()
    }

    private final class ReselectView: NSView {
        var action: (@MainActor () -> Void)?
        private var monitor: Any?

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            stop()
            guard window != nil else { return }
            monitor = NSEvent.addLocalMonitorForEvents(matching: .leftMouseDown) { [weak self] event in
                MainActor.assumeIsolated {
                    if let self = self, self.clicksSelectedRow(event) {
                        self.action?()
                    }
                }
                return event
            }
        }

        func stop() {
            monitor.map(NSEvent.removeMonitor)
            monitor = nil
        }

        private func clicksSelectedRow(_ event: NSEvent) -> Bool {
            guard let window = window, event.window === window, event.clickCount == 1,
                  event.modifierFlags.intersection([.command, .shift, .control, .option]).isEmpty,
                  let content = window.contentView, let frame = content.superview,
                  let table = content.hitTest(frame.convert(event.locationInWindow, from: nil))?
                    .firstAncestor(NSTableView.self),
                  table.effectiveStyle == .sourceList
            else { return false }
            let row = table.row(at: table.convert(event.locationInWindow, from: nil))
            return row >= 0 && row == table.selectedRow
        }
    }
}
