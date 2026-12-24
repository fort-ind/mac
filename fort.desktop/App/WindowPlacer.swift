import CoreGraphics

enum WindowPlacer {
    static let mainSize = CGSize(width: 960, height: 700)
    static let minimumSize = CGSize(width: 640, height: 420)
    static let detachedSize = CGSize(width: 560, height: 640)
    static let gap: CGFloat = 12

    static func beside(_ parent: CGRect, size: CGSize, within area: CGRect) -> CGRect {
        let width = min(size.width, area.width)
        let height = min(size.height, area.height)
        let right = parent.maxX + gap
        let left = parent.minX - gap - width
        let x: CGFloat
        if right + width <= area.maxX {
            x = right
        } else if left >= area.minX {
            x = left
        } else {
            x = min(max(parent.midX - width / 2 + gap * 3, area.minX), area.maxX - width)
        }
        let y = min(max(parent.midY - height / 2, area.minY), area.maxY - height)
        return CGRect(x: x.rounded(), y: y.rounded(), width: width, height: height)
    }
}
