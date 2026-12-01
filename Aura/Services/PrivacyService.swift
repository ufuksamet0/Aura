import Foundation
import SwiftData

enum PrivacyLevel { case local, cloudOptIn }

@MainActor
protocol PrivacyService {
    var level: PrivacyLevel { get set }
    func export() throws -> Data
    func erase() throws
}

@MainActor
final class PrivacyServiceImpl: PrivacyService {
    var level: PrivacyLevel = .local
    private let context: ModelContext
    private let eraseDeviceSettings: Bool
    init(context: ModelContext, eraseDeviceSettings: Bool = true) { self.context = context; self.eraseDeviceSettings = eraseDeviceSettings }
    func export() throws -> Data {
        let conversations = try context.fetch(FetchDescriptor<Conversation>())
        let memories = try context.fetch(FetchDescriptor<MemoryItem>())
        let docs = try context.fetch(FetchDescriptor<DocumentRecord>())
        let models = try context.fetch(FetchDescriptor<ModelRecord>())
        let runs = try context.fetch(FetchDescriptor<InferenceRun>())
        let data: [String: Any] = [
            "schemaVersion": 1, "exportedAt": ISO8601DateFormatter().string(from: Date()),
            "conversations": conversations.map { c in ["id": c.id.uuidString, "title": c.title, "messages": c.messages.map { ["id": $0.id.uuidString, "role": $0.role, "content": $0.content, "isCloud": $0.isCloud, "sources": $0.sources, "createdAt": $0.createdAt.timeIntervalSince1970] }] as [String: Any] },
            "memories": memories.map { ["id": $0.id.uuidString, "text": $0.text, "provenance": $0.provenance] },
            "documents": docs.map { ["id": $0.id.uuidString, "name": $0.name, "content": $0.content, "checksum": $0.checksum] },
            "models": models.map { ["id": $0.id.uuidString, "name": $0.name] },
            "inferenceRuns": runs.map { ["id": $0.id.uuidString, "prompt": $0.prompt, "output": $0.output, "durationMs": $0.durationMs] as [String: Any] }
        ]
        return try JSONSerialization.data(withJSONObject: data, options: [.prettyPrinted, .sortedKeys])
    }
    func erase() throws {
        for item in try context.fetch(FetchDescriptor<InferenceRun>()) { context.delete(item) }
        for item in try context.fetch(FetchDescriptor<Conversation>()) { context.delete(item) }
        for item in try context.fetch(FetchDescriptor<Message>()) { context.delete(item) }
        for item in try context.fetch(FetchDescriptor<MemoryItem>()) { context.delete(item) }
        for item in try context.fetch(FetchDescriptor<DocumentRecord>()) { context.delete(item) }
        for item in try context.fetch(FetchDescriptor<ModelRecord>()) { context.delete(item) }
        try context.save()
        guard eraseDeviceSettings else { return }
        try ProviderConfiguration.erase()
        UserDefaults.standard.set(false, forKey: "cloudEnabled")
        UserDefaults.standard.set(false, forKey: "hasOnboarded")
    }
}
