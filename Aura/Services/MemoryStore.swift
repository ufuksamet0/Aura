import Foundation
import SwiftData

protocol MemoryStore {
    func search(query: String) -> [MemoryItem]
    func upsert(text: String, provenance: String)
    func delete(item: MemoryItem)
}

final class MemoryStoreImpl: MemoryStore {
    private let context: ModelContext
    init(context: ModelContext) { self.context = context }
    func search(query: String) -> [MemoryItem] {
        let desc = FetchDescriptor<MemoryItem>(predicate: #Predicate { $0.text.localizedStandardContains(query) })
        return (try? context.fetch(desc)) ?? []
    }
    func upsert(text: String, provenance: String) {
        let item = MemoryItem(text: text, provenance: provenance)
        context.insert(item)
    }
    func delete(item: MemoryItem) { context.delete(item) }
}
