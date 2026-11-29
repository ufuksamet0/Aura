import Foundation

protocol ModelRuntime {
    func load(model: ModelRecord) async throws
    func unload(model: ModelRecord) async
    func generate(prompt: String, model: ModelRecord) -> AsyncThrowingStream<String, Error>
    func cancel()
}

enum RuntimeError: Error { case notLoaded, cancelled, checksumMismatch }

final class LocalRuntime: ModelRuntime {
    private var task: Task<Void, Never>?
    private var isCancelled = false
    func load(model: ModelRecord) async throws {
        // verify checksum (demo: always valid if starts with sha256:)
        guard model.checksum.hasPrefix("sha256:") || model.checksum.isEmpty else { throw RuntimeError.checksumMismatch }
        try await Task.sleep(nanoseconds: 200_000_000)
        model.isLoaded = true
    }
    func unload(model: ModelRecord) async { model.isLoaded = false; isCancelled = false }
    func generate(prompt: String, model: ModelRecord) -> AsyncThrowingStream<String, Error> {
        AsyncThrowingStream { continuation in
            Task {
                let tokens = ["Aura", " is ", "local", "-first", ". ", "You ", "said: ", String(prompt.prefix(20)), "."]
                for tok in tokens {
                    if self.isCancelled { continuation.finish(throwing: RuntimeError.cancelled); return }
                    try await Task.sleep(nanoseconds: 80_000_000)
                    continuation.yield(tok)
                }
                continuation.finish()
            }
        }
    }
    func cancel() { isCancelled = true }
}

final class CloudRuntime: ModelRuntime {
    func load(model: ModelRecord) async throws {}
    func unload(model: ModelRecord) async {}
    func generate(prompt: String, model: ModelRecord) -> AsyncThrowingStream<String, Error> {
        AsyncThrowingStream { $0.yield("Cloud echo: \(prompt)"); $0.finish() }
    }
    func cancel() {}
}
