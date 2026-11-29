import Foundation

struct ActionRequest: Identifiable { let id = UUID(); let title: String; let preview: String }
struct ActionReceipt: Identifiable { let id = UUID(); let requestId: UUID; let success: Bool }

protocol ActionService {
    func preview(request: ActionRequest) -> String
    func confirm(request: ActionRequest) async -> ActionReceipt
}

final class ActionServiceImpl: ActionService {
    func preview(request: ActionRequest) -> String { "Preview: \(request.title) — will affect \(request.preview)" }
    func confirm(request: ActionRequest) async -> ActionReceipt { ActionReceipt(requestId: request.id, success: true) }
}
