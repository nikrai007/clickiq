import Foundation
import Testing
@testable import ClickIQApp

@Suite struct CustomProviderTests {
    @Test func routesAndSecrets() throws {
        var item = CustomProvider(name: "Router", base: "https://example.org/v1", model: "vendor/vision", hasKey: true)
        let request = try #require(item.modelsRequest(key: "test"))
        #expect(request.url?.absoluteString == "https://example.org/v1/models")
        #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer test")
        let saved = [item.account: "test"]
        #expect(item.launchKeys(saved) == ["OPENAI_COMPATIBLE_API_KEY": "test"])
        let old = item.account
        item.base = "https://other.example/v1"
        #expect(old != item.account)
        item.format = .anthropic
        let second = try #require(item.modelsRequest(key: "other"))
        #expect(second.value(forHTTPHeaderField: "x-api-key") == "other")
        #expect(second.value(forHTTPHeaderField: "Authorization") == nil)
        #expect(item.launchKeys([item.account: "other"]) == ["ANTHROPIC_API_KEY": "other"])
        for bad in ["http://example.org", "https://user:key@example.org", "https://example.org/?key=x",
                    "https://example.org/#fragment", "file:///tmp", "https://a\\@b", ""] {
            item.base = bad
            #expect(item.modelsRequest(key: "test") == nil)
        }
        item.base = "http://127.0.0.1:8000/v1"
        #expect(item.valid)
        #expect(CustomProvider.modelIDs(Data(#"{"data":[{"id":"b"},{"id":"a"},{"id":"a"}]}"#.utf8)) == ["a","b"])
    }

    @MainActor @Test func saveSwitchEditAndDelete() throws {
        let suite = "ai.clickiq.test." + UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let state = AppState(store: defaults)
        state.applyBrainSettings = {}
        var a = CustomProvider(name: "Gateway", base: "https://example.org/v1", model: "vendor/vision")
        let b = CustomProvider(name: "Local", base: "http://localhost:8080/v1", model: "test")
        #expect(state.saveCustom(a, key: "") == nil)
        #expect(state.providerSpec == "openai-compatible:vendor/vision")
        #expect(state.shownRecipients.contains(a.recipient))
        #expect(!state.brainAccounts.contains("OPENROUTER_API_KEY"))
        #expect(state.saveCustom(b, key: "") == nil)
        let restored = AppState(store: defaults)
        #expect(restored.customProvider == b)
        #expect(restored.customProviders.count == 2)
        a.name = "Updated"
        #expect(state.saveCustom(a, key: "") == nil)
        #expect(state.customProviders.count == 2)
        #expect(state.deleteCustom(a))
        #expect(state.provider == "Demo")
        #expect(state.customProviders == [b])
    }
}
