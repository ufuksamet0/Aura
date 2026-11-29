import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct DocumentsView: View {
    @Environment(\.modelContext) var ctx
    @Query(sort: \DocumentRecord.createdAt, order: .reverse) var docs: [DocumentRecord]
    @State var query = ""
    var body: some View {
        NavigationStack {
            List {
                Section { TextField("Search docs", text: $query) }
                Section {
                    ForEach(docs.filter{ query.isEmpty || $0.name.localizedCaseInsensitiveContains(query)}) { d in
                        VStack(alignment:.leading){ Text(d.name); Text("\(d.size) bytes • \(d.checksum.prefix(12))").font(.caption).foregroundStyle(.secondary) }
                    }.onDelete{ idx in for i in idx { ctx.delete(docs[i]) } }
                }
            }.navigationTitle("Documents")
            .toolbar {
                Button("Import") {
                    // stub: create synthetic doc
                    let rec = DocumentRecord(name: "demo_\(Int.random(in:0...100)).txt", size: 1024, checksum: "sha256:demo")
                    ctx.insert(rec)
                }
            }
        }
    }
}
