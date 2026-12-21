import AppKit
import Observation
import SwiftUI

extension InterfaceFont {
    public func native(size: CGFloat, weight: NSFont.Weight = .regular) -> NSFont {
        let name = self == .avenir ? "AvenirNext-Regular" : self == .helvetica ? "HelveticaNeue" : rawValue
        guard self != .system, let base = NSFont(name: name, size: size) else {
            return NSFont.systemFont(ofSize: size, weight: weight)
        }
        return weight >= .semibold ? NSFontManager.shared.convert(base, toHaveTrait: .boldFontMask) : base
    }
}

@Observable public final class Personalization {
    public static let shared = Personalization()
    private let store: UserDefaults
    public var theme: InterfaceTheme { didSet { store.set(theme.rawValue, forKey: "ui.theme") } }
    public var font: InterfaceFont { didSet { store.set(font.rawValue, forKey: "ui.font") } }

    public func reset() {
        theme = .initial
        font = .initial
    }

    public init(store: UserDefaults = .standard) {
        self.store = store
        theme = InterfaceTheme(rawValue: store.string(forKey: "ui.theme") ?? "") ?? .initial
        font = InterfaceFont(rawValue: store.string(forKey: "ui.font") ?? "") ?? .initial
    }
}
