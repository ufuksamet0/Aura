import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct AuraExport: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var data: Data
    init(data: Data) { self.data = data }
    init(configuration: ReadConfiguration) throws { data = configuration.file.regularFileContents ?? Data() }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper { FileWrapper(regularFileWithContents: data) }
}

struct SettingsView: View {
    @Environment(\.modelContext) private var context
    @AppStorage("cloudEnabled") private var cloudEnabled = false
    @State private var baseURL = ""
    @State private var model = ""
    @State private var apiKey = ""
    @State private var message = ""
    @State private var exportDocument = AuraExport(data: Data())
    @State private var showExport = false
    @State private var confirmErase = false
    var body: some View {
        NavigationStack {
            Form {
                Section("Privacy") {
                    Toggle("Enable cloud requests", isOn: $cloudEnabled)
                    Text("Local processing is the default. Every cloud message requires separate confirmation, including any relevant document context.").font(.caption)
                    Button("Export Data") {
                        do { exportDocument = AuraExport(data: try PrivacyServiceImpl(context: context).export()); showExport = true }
                        catch { message = error.localizedDescription }
                    }
                    Button("Delete All Local Data", role: .destructive) { confirmErase = true }
                }
                Section("Cloud provider") {
                    TextField("HTTPS base URL (ending in /v1)", text: $baseURL)
                    TextField("Model ID", text: $model)
                    SecureField("API key", text: $apiKey)
                    Button("Save to Keychain") {
                        do { try ProviderConfiguration(baseURL: baseURL, model: model, apiKey: apiKey).save(); apiKey = ""; message = "Provider saved securely." }
                        catch { message = error.localizedDescription }
                    }
                    Text("Use the endpoint, API key and model from your AIprovider.md. Credentials stay in this device's Keychain and are excluded from data exports.").font(.caption)
                }
                if !message.isEmpty { Section { Text(message).textSelection(.enabled) } }
                Section("Local model") { Text(LocalRuntime.availabilityMessage ?? "Apple Intelligence is available on this device.") }
            }.navigationTitle("Settings")
            .onAppear {
                if let saved = try? ProviderConfiguration.load() { baseURL = saved.baseURL; model = saved.model }
            }
            .fileExporter(isPresented: $showExport, document: exportDocument, contentType: .json, defaultFilename: "Aura-export") { result in
                if case .failure(let error) = result { message = error.localizedDescription }
            }
            .confirmationDialog("Delete all conversations, documents, memories, models and provider credentials?", isPresented: $confirmErase, titleVisibility: .visible) {
                Button("Delete All Data", role: .destructive) {
                    do { try PrivacyServiceImpl(context: context).erase() } catch { message = error.localizedDescription }
                }
                Button("Cancel", role: .cancel) {}
            }
        }
    }
}
