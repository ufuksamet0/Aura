import SwiftUI

struct SettingsView: View {
    @AppStorage("cloudEnabled") var cloudEnabled = false
    @State var exportData: Data?
    var body: some View {
        NavigationStack {
            Form {
                Section("Privacy") {
                    Toggle("Allow cloud fallback", isOn: $cloudEnabled)
                    Text(cloudEnabled ? "Cloud indicator will show per-message." : "Default local — no network calls.").font(.caption).foregroundStyle(.secondary)
                    Button("Export Data") {
                        let svc = PrivacyServiceImpl()
                        svc.level = cloudEnabled ? .cloudOptIn : .local
                        exportData = svc.export()
                    }
                    if let d = exportData { Text("\(d.count) bytes exported").font(.caption) }
                    Button("Delete All Local Data", role:.destructive) {
                        PrivacyServiceImpl().erase()
                    }
                }
                Section("Watch") {
                    Text("Watch companion: unavailable on this device").foregroundStyle(.secondary)
                    Text("Minimal data sync with consent").font(.caption)
                }
                Section("About") {
                    Text("Aura 0.6.0 • Local-first • No cloud account required")
                }
            }.navigationTitle("Settings")
        }
    }
}
