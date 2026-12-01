import Foundation
import SwiftData

@MainActor
protocol ChatService {
    func send(prompt: String, conversation: Conversation, context: ChatContext) -> AsyncThrowingStream<String, Error>
}

struct ChatContext {
    var useCloud: Bool
    var model: ModelRecord?
}

@MainActor
final class ChatServiceImpl: ChatService {
    private let runtime: ModelRuntime
    init(runtime: ModelRuntime) { self.runtime = runtime }
    func send(prompt: String, conversation: Conversation, context: ChatContext) -> AsyncThrowingStream<String, Error> {
        guard let model = context.model else {
            return AsyncThrowingStream { $0.finish(throwing: RuntimeError.notLoaded) }
        }
        return runtime.generate(prompt: prompt, model: model)
    }
}
