import Foundation
import Testing
@testable import ClickIQApp

@MainActor @Test func appVisibilityDefaultsSwitchingAndPersistence() throws {
    let suite = "ai.clickiq.visibility." + UUID().uuidString
    let store = try #require(UserDefaults(suiteName: suite))
    defer { store.removePersistentDomain(forName: suite) }
    let state = AppState(store: store)
    #expect(!state.showInDock && state.showInMenuBar && state.keepRunning)
    var changes = 0
    state.visibilityChanged = { changes += 1 }
    state.showInDock = true
    #expect(state.showInDock && state.showInMenuBar)
    state.showInMenuBar = false
    state.keepRunning = false
    let restored = AppState(store: store)
    #expect(restored.showInDock && !restored.showInMenuBar && !restored.keepRunning)
    state.showInDock = false
    #expect(!state.showInDock && state.showInMenuBar)
    state.showInMenuBar = false
    #expect(state.showInDock && !state.showInMenuBar)
    #expect(changes == 4)
}
