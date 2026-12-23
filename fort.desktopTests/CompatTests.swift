import AppKit
import SwiftUI
import Testing
@testable import fort_desktop

@MainActor
struct CompatTests {
    @MainActor
    final class Model: ObservableObject {
        @Published var id = 1
        @Published var isShown = true
        var started: [Int] = []
        var cancelled: [Int] = []

        func run(_ id: Int) async {
            started.append(id)
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 5_000_000)
            }
            cancelled.append(id)
        }
    }

    struct Probe: View {
        @ObservedObject var model: Model
        let usesFallback: Bool

        var body: some View {
            VStack {
                if model.isShown {
                    content
                }
            }
            .frame(width: 50, height: 50)
        }

        @ViewBuilder private var content: some View {
            let id = model.id
            let model = model
            if usesFallback {
                Color.red.modifier(FallbackTask(id: id) { await model.run(id) })
            } else {
                Color.red.fortTask(id: id) { await model.run(id) }
            }
        }
    }

    @Test(arguments: [true, false])
    func taskRestartsAndCancels(usesFallback: Bool) async {
        let model = Model()
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 50, height: 50),
            styleMask: .borderless,
            backing: .buffered,
            defer: false
        )
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: Probe(model: model, usesFallback: usesFallback))
        window.orderFrontRegardless()
        defer { window.close() }

        await wait { model.started == [1] }
        #expect(model.started == [1])
        model.id = 2
        await wait { model.started == [1, 2] && model.cancelled == [1] }
        #expect(model.started == [1, 2])
        #expect(model.cancelled == [1])
        model.isShown = false
        await wait { model.cancelled == [1, 2] }
        #expect(model.started == [1, 2])
        #expect(model.cancelled == [1, 2])
    }

    @Test func confirmationButtons() {
        let alert = Compat.confirmation(title: "a", message: "b", action: "c", isDestructive: true)
        #expect(alert.buttons.map(\.title) == ["c", Strings.text("common.cancel")])
        #expect(alert.buttons[0].hasDestructiveAction)
        #expect(alert.buttons[1].keyEquivalent == "\u{1b}")
    }

    private func wait(until condition: () -> Bool) async {
        for _ in 0..<400 where !condition() {
            try? await Task.sleep(nanoseconds: 10_000_000)
        }
    }
}
