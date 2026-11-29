import SwiftData

func makeContainer(inMemory: Bool = false) -> ModelContainer {
    let config = ModelConfiguration(isStoredInMemoryOnly: inMemory)
    return try! ModelContainer(for: Conversation.self, Message.self, MemoryItem.self, DocumentRecord.self, ModelRecord.self, InferenceRun.self, configurations: config)
}
