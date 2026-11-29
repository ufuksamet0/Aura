import SwiftUI
import SwiftData

struct ModelsView: View {
    @Environment(\.modelContext) var ctx
    @Query(sort: \ModelRecord.createdAt) var models: [ModelRecord]
    var body: some View {
        NavigationStack {
            List {
                ForEach(models){ m in
                    HStack {
                        VStack(alignment:.leading){ Text(m.name).bold(); Text("\(m.quantization) • \(m.sizeMB) MB").font(.caption).foregroundStyle(.secondary) }
                        Spacer()
                        if m.isLoaded { Text("Loaded").font(.caption).padding(4).background(Color.green.opacity(0.2)).clipShape(Capsule()) }
                        else { Button("Load") { Task { let rt = LocalRuntime(); try? await rt.load(model: m) } } }
                    }
                }.onDelete{ idx in for i in idx { ctx.delete(models[i]) } }
            }.navigationTitle("Models")
            .toolbar {
                Button("Add Demo") {
                    let m = ModelRecord(name: "tiny-llm", quantization: "q4_0", sizeMB: 400, checksum: "sha256:abc123")
                    ctx.insert(m)
                }
            }
            if models.isEmpty {
                ContentUnavailableView("No models", systemImage: "cpu", description: Text("Downloaded models appear here. Checksum verified on load."))
            }
        }
    }
}
