import CoreGraphics
import Testing
@testable import fort_desktop

struct WindowPlacerTests {
    private let area = CGRect(x: 0, y: 0, width: 1920, height: 1055)
    private let size = CGSize(width: 560, height: 640)

    @Test func rightWhenItFits() {
        let parent = CGRect(x: 100, y: 100, width: 960, height: 700)
        #expect(WindowPlacer.beside(parent, size: size, within: area) == CGRect(x: 1072, y: 130, width: 560, height: 640))
    }

    @Test func leftWhenRightIsFull() {
        let parent = CGRect(x: 900, y: 100, width: 960, height: 700)
        #expect(WindowPlacer.beside(parent, size: size, within: area).maxX == 888)
    }

    @Test(arguments: [
        CGRect(x: 0, y: 0, width: 1920, height: 1055),
        CGRect(x: 480, y: 160, width: 960, height: 700),
        CGRect(x: -400, y: -300, width: 960, height: 700),
        CGRect(x: 1500, y: 900, width: 960, height: 700)
    ])
    func staysOnTheScreen(parent: CGRect) {
        #expect(area.contains(WindowPlacer.beside(parent, size: size, within: area)))
    }

    @Test func shrinksToASmallScreen() {
        let small = CGRect(x: 0, y: 0, width: 500, height: 400)
        #expect(WindowPlacer.beside(small, size: size, within: small) == small)
    }
}
