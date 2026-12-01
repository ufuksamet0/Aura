import SwiftUI
import SwiftData

struct MemoryView: View {
    @Environment(\.modelContext) var ctx
    @Query(sort: \MemoryItem.createdAt, order: .reverse) var items: [MemoryItem]
    @State private var query = ""
    @State private var newText = ""
    var filtered: [MemoryItem] { query.isEmpty ? items : items.filter{ $0.text.localizedCaseInsensitiveContains(query)} }
    var body: some View {
        NavigationStack {
            List {
                Section("Search") { TextField("Search memory", text: $query) }
                Section("Add (user-approved)") {
                    TextField("New memory", text: $newText)
                    Button("Save") { let m = MemoryItem(text: newText, provenance: "user"); ctx.insert(m); newText = "" }.disabled(newText.isEmpty)
                }
                Section("Items") {
                    ForEach(filtered) { m in
                        VStack(alignment:.leading){ Text(m.text); Text(m.provenance).font(.caption).foregroundStyle(.secondary) }
                        .swipeActions { Button("Delete", role:.destructive){ ctx.delete(m) } }
                    }
                }
            }.navigationTitle("Memory")
        }
    }
}
