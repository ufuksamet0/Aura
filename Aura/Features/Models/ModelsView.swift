import SwiftUI
import SwiftData

struct ModelsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \ModelRecord.createdAt) private var models: [ModelRecord]
    @State private var message = ""
    var body: some View {
        NavigationStack {
            List {
                Section("On-device inference") {
                    Text(LocalRuntime.availabilityMessage ?? "Apple Intelligence is ready. The system manages model downloads and integrity.")
                    Button("Add Apple Intelligence") {
                        if !models.contains(where: { $0.name == "Apple Intelligence" }) {
                            context.insert(ModelRecord(name: "Apple Intelligence", quantization: "System managed", sizeMB: 0, checksum: ""))
                            do { try context.save() } catch { message = error.localizedDescription }
                        }
                    }
                }
                ForEach(models) { model in
                    HStack {
                        VStack(alignment: .leading) { Text(model.name); Text(model.quantization).font(.caption).foregroundStyle(.secondary) }
                        Spacer()
                        Button(model.isLoaded ? "Unload" : "Load") {
                            Task {
                                let runtime = LocalRuntime()
                                do {
                                    if model.isLoaded { await runtime.unload(model: model) } else { try await runtime.load(model: model) }
                                    try context.save()
                                } catch { message = error.localizedDescription }
                            }
                        }
                    }
                }.onDelete { offsets in for index in offsets { context.delete(models[index]) }; try? context.save() }
                if !message.isEmpty { Text(message).foregroundStyle(.red) }
            }.navigationTitle("Models")
        }
    }
}
