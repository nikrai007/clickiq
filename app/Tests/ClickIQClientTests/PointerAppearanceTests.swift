import Mascot
import SwiftUI
import Testing
@testable import ClickIQClient

@Suite struct PointerAppearanceTests {
    @Test func sharedHandFitsCanvasAndTouchesTarget() {
        let frame = CGRect(x: 0, y: 0, width: 28, height: 28)
        let path = HandShape().path(in: frame)
        #expect(frame.contains(path.boundingRect))
        #expect(path.contains(CGPoint(x: 3.1, y: 3.1)))
        #expect(path.contains(CGPoint(x: 16, y: 16)))
        #expect(!path.contains(CGPoint.zero))
    }

    @Test func paletteAndStatusColors() {
        #expect(PointerAppearance.defaultFinish == .glass)
        #expect(PointerAppearance.defaultPalette == .iris)
        #expect(PointerPalette.iris.rgb(0) == 0x8F56D5)
        #expect(PointerFinish.allCases == [.glass, .matte, .solid, .outline])
        #expect(PointerPalette.custom.rgb(0x112233) == 0x112233)
        #expect(PointerPalette.black.rgb(0) == 0x202124)
        let appearance = PointerAppearance()
        #expect(appearance.colors(for: .done) == [Theme.Palette.landed])
        #expect(appearance.colors(for: .error) == [Theme.Palette.cutaway])
        #expect(appearance.colors(for: .paused) == [Theme.Palette.hold])
    }
}
