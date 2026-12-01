import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct DocumentsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \DocumentRecord.createdAt, order: .reverse) private var documents: [DocumentRecord]
    @State private var query = ""
    @State private var importing = false
    @State private var message = ""
    private var filtered: [DocumentRecord] { documents.filter { query.isEmpty || $0.name.localizedCaseInsensitiveContains(query) || $0.content.localizedCaseInsensitiveContains(query) } }
    var body: some View {
        NavigationStack {
            List {
                if !message.isEmpty { Text(message).foregroundStyle(.red) }
                ForEach(filtered) { document in
                    NavigationLink {
                        ScrollView { Text(document.content).textSelection(.enabled).padding() }.navigationTitle(document.name)
                    } label: {
                        VStack(alignment: .leading) { Text(document.name); Text("\(document.size) bytes · \(document.checksum.prefix(20))").font(.caption).foregroundStyle(.secondary) }
                    }
                }.onDelete { offsets in for index in offsets { context.delete(filtered[index]) }; try? context.save() }
            }
            .overlay { if documents.isEmpty { ContentUnavailableView("No documents", systemImage: "doc", description: Text("Import a text or PDF file. Its content stays on your device.")) } }
            .searchable(text: $query, prompt: "Search document contents")
            .navigationTitle("Documents")
            .toolbar { Button("Import", systemImage: "square.and.arrow.down") { importing = true } }
            .fileImporter(isPresented: $importing, allowedContentTypes: [.plainText, .pdf]) { result in
                do {
                    let document = try DocumentServiceImpl().importFile(url: result.get())
                    context.insert(document); try context.save(); message = ""
                } catch { message = error.localizedDescription }
            }
        }
    }
}
