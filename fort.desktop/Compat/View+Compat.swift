import SwiftUI

extension View {
    func fortBackground<Content: View>(
        alignment: Alignment = .center,
        @ViewBuilder content: () -> Content
    ) -> some View {
        background(content(), alignment: alignment)
    }

    func fortOverlay<Content: View>(
        alignment: Alignment = .center,
        @ViewBuilder content: () -> Content
    ) -> some View {
        overlay(content(), alignment: alignment)
    }

    func fortForeground(_ color: Color) -> some View {
        foregroundColor(color)
    }

    func fortTask(_ action: @escaping @MainActor @Sendable () async -> Void) -> some View {
        fortTask(id: 0, action)
    }

    @ViewBuilder
    func fortTask<ID: Equatable>(
        id: ID,
        _ action: @escaping @MainActor @Sendable () async -> Void
    ) -> some View {
        if #available(macOS 13, *), Tier.allowsModernShell {
            task(id: id, action)
        } else {
            modifier(FallbackTask(id: id, action: action))
        }
    }
}

struct FallbackTask<ID: Equatable>: ViewModifier {
    let id: ID
    let action: @MainActor @Sendable () async -> Void

    @State private var generation = 0

    func body(content: Content) -> some View {
        content
            .background(FallbackTaskRunner(action: action).id(generation))
            .onChange(of: id) { _ in generation += 1 }
    }
}

private struct FallbackTaskRunner: View {
    let action: @MainActor @Sendable () async -> Void

    @State private var task: Task<Void, Never>?

    var body: some View {
        Color.clear
            .onAppear {
                task?.cancel()
                task = Task { await action() }
            }
            .onDisappear {
                task?.cancel()
                task = nil
            }
    }
}
