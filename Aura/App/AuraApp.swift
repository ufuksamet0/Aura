import SwiftUI
import SwiftData

@main
struct AuraApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(for: [Conversation.self, Message.self, MemoryItem.self, DocumentRecord.self, ModelRecord.self, InferenceRun.self])
        }
    }
}
