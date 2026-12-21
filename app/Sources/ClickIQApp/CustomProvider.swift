import ClickIQClient
import ClickIQCore
import SwiftUI
import CryptoKit

struct CustomProvider: Identifiable, Codable, Equatable {
    enum Format: String, Codable, CaseIterable {
        case openAI = "OpenAI Chat Completions"
        case anthropic = "Anthropic Messages"
        var vendor: String { self == .openAI ? "openai-compatible" : "anthropic" }
        var prefix: String { vendor.uppercased().replacingOccurrences(of: "-", with: "_") }
    }

    var id = UUID()
    var name = ""
    var base = ""
    var model = ""
    var format = Format.openAI
    var hasKey = false
    var selection: String { "Custom · " + name }
    // Bind the secret to both the profile and the exact destination, even
    // if an older settings snapshot is restored while Keychain survives.
    var account: String {
        let destination = Data((format.vendor + "|" + base).utf8)
        return "custom." + id.uuidString + "." + Data(SHA256.hash(data: destination)).base64EncodedString()
    }
    var keyVariable: String { format.prefix + "_API_KEY" }
    var endpointVariable: String { "CLICKIQ_" + format.prefix + "_BASE_URL" }
    var recipient: String { "Custom provider at " + base }
    var validBase: Bool {
        guard base.count <= 1024, KeyCheck.brainAllows(baseURL: base),
              let parts = URLComponents(string: base), parts.url != nil,
              parts.query == nil, parts.fragment == nil,
              !base.contains("\\"), !base.contains("%"),
              base.rangeOfCharacter(from: .whitespacesAndNewlines.union(.controlCharacters)) == nil
        else { return false }
        return parts.port.map { (1...65535).contains($0) } ?? true
    }
    var validModel: Bool {
        !model.isEmpty && model.count <= 256 &&
            model.rangeOfCharacter(from: .whitespacesAndNewlines.union(.controlCharacters)) == nil
    }
    var valid: Bool {
        validBase && validModel && !name.isEmpty && name.count <= 64 &&
            name.rangeOfCharacter(from: .controlCharacters) == nil
    }

    func sameDestination(as other: Self) -> Bool { base == other.base && format == other.format }

    func launchKeys(_ saved: [String: String]) -> [String: String] {
        var result = saved
        let secret = result.removeValue(forKey: account)
        result[keyVariable] = hasKey ? secret : nil
        return result
    }

    func modelsRequest(key: String) -> URLRequest? {
        guard validBase, let url = URL(string: base + "/models"),
              key.rangeOfCharacter(from: .controlCharacters) == nil else { return nil }
        var request = URLRequest(url: url, timeoutInterval: 12)
        if format == .anthropic {
            request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
            request.setValue(key, forHTTPHeaderField: "x-api-key")
        } else if !key.isEmpty {
            request.setValue("Bearer " + key, forHTTPHeaderField: "Authorization")
        }
        return request
    }

    static func modelIDs(_ data: Data) -> [String]? {
        guard let ids = AppState.ollamaModelNames(data) else { return nil }
        return Set(ids.filter { !$0.isEmpty && $0.count <= 256 }).sorted()
    }
}

// Never forward a saved key to a redirect target.
private final class NoProviderRedirect: NSObject, URLSessionTaskDelegate {
    func urlSession(_ session: URLSession, task: URLSessionTask,
                    willPerformHTTPRedirection response: HTTPURLResponse,
                    newRequest request: URLRequest, completionHandler: @escaping (URLRequest?) -> Void) {
        completionHandler(nil)
    }
}

extension AppState {
    var customProvider: CustomProvider? { customProviders.first { $0.selection == provider } }

    func selectCustom(_ item: CustomProvider) {
        provider = item.selection
        model = item.model
        applyBrainSettings()
    }

    func saveCustom(_ item: CustomProvider, key: String) -> String? {
        guard item.valid else { return "Enter a name, a valid API base URL and a model ID." }
        guard !customProviders.contains(where: { $0.id != item.id && $0.name.localizedCaseInsensitiveCompare(item.name) == .orderedSame }) else {
            return "Choose a different provider name."
        }
        let old = customProviders.first { $0.id == item.id }
        var saved = item
        saved.hasKey = !key.isEmpty || (old?.hasKey == true && old?.sameDestination(as: item) == true)
        guard saved.hasKey || saved.format == .openAI else { return "Enter an Anthropic-compatible API key." }
        if old?.hasKey == true && !saved.hasKey {
            return "Enter a new key for the changed destination or add it as a separate provider."
        }
        if !key.isEmpty {
            guard key.rangeOfCharacter(from: .controlCharacters) == nil,
                  KeychainStore.save(key, account: saved.account) else { return "Could not store this key in Keychain." }
        }
        if let old, old.hasKey, old.account != saved.account, !KeychainStore.deleteIfPresent(account: old.account) {
            KeychainStore.delete(account: saved.account)
            return "Could not remove the old key. Check Keychain access."
        }
        var list = customProviders
        if let i = list.firstIndex(where: { $0.id == item.id }) { list[i] = saved } else { list.append(saved) }
        customProviders = list
        selectCustom(saved)
        return nil
    }

    func deleteCustom(_ item: CustomProvider) -> Bool {
        if item.hasKey && !KeychainStore.deleteIfPresent(account: item.account) { return false }
        if provider == item.selection { chooseModel("Demo") }
        customProviders.removeAll { $0.id == item.id }
        return true
    }
}

struct CustomProviderControls: View {
    @ObservedObject var state: AppState
    @ViewState private var editor: CustomProvider?
    @ViewState private var removing: CustomProvider?
    @ViewState private var deleteError = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button("+ Add Custom Provider") { editor = CustomProvider() }
                .buttonStyle(.link)
            ForEach(state.customProviders) { item in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.name).font(T.text(size: 13, weight: .semibold))
                        Text(item.model + " · " + item.base).font(T.caption).foregroundStyle(.secondary)
                            .lineLimit(1).truncationMode(.middle).help(item.base)
                    }
                    Spacer()
                    if state.provider == item.selection { Text("Selected").font(T.caption) }
                    else { Button("Use") { state.selectCustom(item) } }
                    Button("Edit") { editor = item }
                    Button("Delete", role: .destructive) { removing = item }
                }.buttonStyle(.bordered)
            }
            if deleteError { Text("Could not delete the key. Check Keychain access.").foregroundStyle(.red) }
        }
        .sheet(item: $editor) { item in ProviderEditor(state: state, original: item) }
        .confirmationDialog("Delete this provider and its saved key?", isPresented: Binding(
            get: { removing != nil }, set: { if !$0 { removing = nil } }), titleVisibility: .visible,
            presenting: removing) { item in
                Button("Delete " + item.name, role: .destructive) { deleteError = !state.deleteCustom(item) }
            }
    }
}

private struct ProviderEditor: View {
    @ObservedObject var state: AppState
    let original: CustomProvider
    @Environment(\.dismiss) var dismiss
    @ViewState private var draft: CustomProvider
    @ViewState private var key = ""
    @ViewState private var models: [String] = []
    @ViewState private var message = ""
    @ViewState private var busy = false

    init(state: AppState, original: CustomProvider) {
        self.state = state
        self.original = original
        _draft = State(initialValue: original)
    }

    var keepsKey: Bool { original.hasKey && original.sameDestination(as: draft) }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(original.name.isEmpty ? "Add Custom Provider" : "Edit Custom Provider")
                .font(T.text(size: 21, weight: .bold))
            Form {
                TextField("Provider name", text: $draft.name, prompt: Text("My router"))
                Picker("API format", selection: $draft.format) {
                    ForEach(CustomProvider.Format.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                TextField("Base URL", text: $draft.base, prompt: Text("https://gateway.example/v1"))
                SecureField("API key", text: $key, prompt: Text(keepsKey ? "Saved · leave blank to keep" : "Stored in Keychain"))
                HStack {
                    TextField("Model ID", text: $draft.model, prompt: Text("vendor/model"))
                    if !models.isEmpty {
                        Menu("Choose") {
                            ForEach(models, id: \.self) { id in Button(id) { draft.model = id } }
                        }.fixedSize()
                    }
                }
            }.textFieldStyle(.roundedBorder).disabled(busy)
            Text("Use HTTPS or local HTTP. Both checks request /models only. If unavailable, enter a model ID manually. Use a vision model for screen tasks.")
                .font(T.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            HStack {
                Button("Fetch Models") { check(fetch: true) }
                Button("Test Connection") { check(fetch: false) }
                if busy { ProgressView().controlSize(.small) }
            }.disabled(busy)
            Text(message).font(T.callout).frame(minHeight: 32, alignment: .topLeading)
            Divider()
            HStack {
                Spacer()
                Button("Cancel") { dismiss() }.keyboardShortcut(.cancelAction)
                Button("Save and Use") {
                    normalize()
                    if let problem = state.saveCustom(draft, key: key) { message = problem }
                    else { dismiss() }
                }.buttonStyle(.borderedProminent).keyboardShortcut(.defaultAction).disabled(busy)
            }
        }
        .padding(24).frame(width: 510).background(InterfaceGlass())
        .onChange(of: draft.base) { old, new in
            if old.trimmingCharacters(in: .whitespacesAndNewlines).trimmingCharacters(in: CharacterSet(charactersIn: "/")) != new {
                key = ""; models = []; message = ""
            }
        }
        .onChange(of: draft.format) { key = ""; models = []; message = "" }
    }

    func normalize() {
        draft.name = draft.name.trimmingCharacters(in: .whitespacesAndNewlines)
        draft.model = draft.model.trimmingCharacters(in: .whitespacesAndNewlines)
        draft.base = draft.base.trimmingCharacters(in: .whitespacesAndNewlines)
        while draft.base.hasSuffix("/") { draft.base.removeLast() }
        key = key.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func check(fetch: Bool) {
        normalize()
        let secret = key.isEmpty && keepsKey ? KeychainStore.read(account: original.account) : key
        guard let secret, !secret.isEmpty || draft.format == .openAI,
              let request = draft.modelsRequest(key: secret) else {
            message = "Check the API key and base URL. Use HTTPS or local HTTP without credentials or query parameters."
            return
        }
        busy = true
        message = ""
        Task { @MainActor in
            defer { busy = false }
            let session = URLSession(configuration: .ephemeral)
            defer { session.invalidateAndCancel() }
            do {
                let (bytes, response) = try await session.bytes(for: request, delegate: NoProviderRedirect())
                guard let http = response as? HTTPURLResponse else { throw URLError(.badServerResponse) }
                guard (200..<300).contains(http.statusCode) else {
                    message = "Models endpoint returned HTTP \(http.statusCode). Check the URL and key."
                    return
                }
                var data = Data()
                for try await byte in bytes {
                    guard data.count < 4_194_304 else { throw URLError(.dataLengthExceedsMaximum) }
                    data.append(byte)
                }
                guard let ids = CustomProvider.modelIDs(data) else {
                    message = "Unexpected model list. Check the base URL or enter a model manually."
                    return
                }
                if fetch { models = ids }
                message = fetch ? "\(ids.count) models found. Choose a model or type its ID." : "Connected to the models endpoint. Model inference has not been tested."
            } catch { message = "Could not read /models. Check the endpoint or enter a model manually." }
        }
    }
}
