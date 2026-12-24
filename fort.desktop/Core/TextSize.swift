import AppKit
import SwiftUI

struct TextSize: Equatable, Sendable {
    static let scales: [CGFloat] = [0.85, 0.92, 1, 1.12, 1.25, 1.4, 1.6, 1.85]
    static let actual = TextSize(step: 0)
    static let steps = -2...5

    let step: Int

    init(step: Int) {
        self.step = min(max(step, Self.steps.lowerBound), Self.steps.upperBound)
    }

    var scale: CGFloat { Self.scales[step - Self.steps.lowerBound] }
    var bigger: TextSize { TextSize(step: step + 1) }
    var smaller: TextSize { TextSize(step: step - 1) }

    func font(_ style: NSFont.TextStyle) -> Font {
        .system(size: (NSFont.preferredFont(forTextStyle: style).pointSize * scale).rounded())
    }
}
