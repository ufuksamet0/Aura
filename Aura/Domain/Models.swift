import SwiftData
import Foundation

@Model
final class Conversation {
    @Attribute(.unique) var id: UUID
    var title: String
    var createdAt: Date
    @Relationship(deleteRule: .cascade, inverse: \Message.conversation) var messages: [Message] = []
    var isLocal: Bool = true
    init(title: String = "New Chat") { self.id = UUID(); self.title = title; self.createdAt = Date(); }
}

@Model
final class Message {
    @Attribute(.unique) var id: UUID
    var role: String // user/assistant
    var content: String
    var createdAt: Date
    var isCloud: Bool = false
    var sources: [String] = []
    var conversation: Conversation?
    init(role: String, content: String, isCloud: Bool = false) { self.id = UUID(); self.role = role; self.content = content; self.createdAt = Date(); self.isCloud = isCloud }
}

@Model
final class MemoryItem {
    @Attribute(.unique) var id: UUID
    var text: String
    var provenance: String
    var createdAt: Date
    var isLocal: Bool = true
    init(text: String, provenance: String = "user") { self.id = UUID(); self.text = text; self.provenance = provenance; self.createdAt = Date() }
}

@Model
final class DocumentRecord {
    @Attribute(.unique) var id: UUID
    var name: String
    var content: String = ""
    var size: Int
    var checksum: String
    var createdAt: Date
    init(name: String, size: Int, checksum: String) { self.id = UUID(); self.name = name; self.size = size; self.checksum = checksum; self.createdAt = Date() }
}

@Model
final class ModelRecord {
    @Attribute(.unique) var id: UUID
    var name: String
    var quantization: String
    var sizeMB: Int
    var checksum: String
    var isLoaded: Bool = false
    var createdAt: Date
    init(name: String, quantization: String, sizeMB: Int, checksum: String) { self.id = UUID(); self.name = name; self.quantization = quantization; self.sizeMB = sizeMB; self.checksum = checksum; self.createdAt = Date() }
}

@Model
final class InferenceRun {
    @Attribute(.unique) var id: UUID
    var modelId: UUID?
    var prompt: String
    var output: String
    var durationMs: Int
    var createdAt: Date
    init(prompt: String, output: String, durationMs: Int) { self.id = UUID(); self.prompt = prompt; self.output = output; self.durationMs = durationMs; self.createdAt = Date() }
}
