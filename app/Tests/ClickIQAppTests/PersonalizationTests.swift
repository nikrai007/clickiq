import AppKit
import ClickIQClient
import Testing
@testable import ClickIQApp

@Suite struct PersonalizationTests {
    @Test func defaultsPersistenceAndReset() throws {
        let id = "ClickIQ.PersonalizationTests." + UUID().uuidString
        let store = try #require(UserDefaults(suiteName: id))
        defer { store.removePersistentDomain(forName: id) }
        store.set("Glass", forKey: "pointer.finish")
        let ui = Personalization(store: store)
        #expect(ui.theme == .iris && ui.font == .georgia)
        ui.theme = .aurora
        ui.font = .avenir
        let reopened = Personalization(store: store)
        #expect(reopened.theme == .aurora && reopened.font == .avenir)
        reopened.reset()
        let reset = Personalization(store: store)
        #expect(reset.theme == .iris && reset.font == .georgia)
        #expect(store.string(forKey: "pointer.finish") == "Glass")
    }

    @Test(arguments: InterfaceTheme.allCases)
    func contrast(_ theme: InterfaceTheme) {
        let c = theme.colors
        #expect(OB.contrast(c.button, 0xFFFFFF) >= 4.5)
        #expect(OB.contrast(c.button, c.dark) >= 3)
        #expect(OB.contrast(c.button, c.light) >= 3)
        #expect(OB.contrast(c.accent, c.light) >= 4.5)
        #expect(OB.contrast(c.night, c.dark) >= 4.5)
    }

    @MainActor @Test func fontFamilies() {
        for font in InterfaceFont.allCases where font != .system {
            #expect(font.native(size: 13).familyName == font.rawValue)
            #expect(font.native(size: 13, weight: .semibold).familyName == font.rawValue)
        }
    }
}
