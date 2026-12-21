import AppKit
import SwiftUI

public struct PointerAppearance: DynamicProperty {
    public static let defaultFinish = PointerFinish.initial
    public static let defaultPalette = PointerPalette.initial
    @AppStorage("pointer.finish") public var finish = PointerAppearance.defaultFinish
    @AppStorage("pointer.palette") public var palette = PointerAppearance.defaultPalette
    @AppStorage("pointer.customRGB") public var customRGB = PointerDefaults.customRGB
    @AppStorage("pointer.size") public var size = PointerDefaults.size
    public init() {}

    public var scale: CGFloat { min(PointerDefaults.sizes.upperBound, max(PointerDefaults.sizes.lowerBound, size)) / 28 }
    public var color: Color { Color(nsColor: NSColor(hex: UInt32(palette.rgb(customRGB)))) }

    public func setCustom(_ color: Color) {
        guard let c = NSColor(color).usingColorSpace(.sRGB) else { return }
        customRGB = [c.redComponent, c.greenComponent, c.blueComponent].reduce(0) {
            ($0 << 8) | Int((min(1, max(0, $1)) * 255).rounded())
        }
        palette = .custom
    }

    func colors(for state: BuddyState) -> [Color] {
        switch state {
        case .done: return [Theme.Palette.landed]
        case .error: return [Theme.Palette.cutaway]
        case .waiting, .paused: return [Theme.Palette.hold]
        default:
            switch palette {
            case .iris: return [Color(nsColor: NSColor(hex: 0xE4A6FC)), color, Color(nsColor: NSColor(hex: 0x5154BC))]
            case .prism: return [Color(nsColor: NSColor(hex: 0x55DEEF)), color, Color(nsColor: NSColor(hex: 0xA761EA))]
            default: return [color]
            }
        }
    }
}
