# API — Aura (native, no HTTP)
Aura is a native iOS app; interface contracts are Swift protocols, not HTTP. For portfolio, the “API” is the set of service protocols.

| Service | Protocol | Key methods |
|---|---|---|
| Local runtime | `ModelRuntime` | `load(model:)`, `generate(prompt:model:) -> AsyncThrowingStream<String>`, `cancel()` |
| Conversation | `ChatService` | `send(prompt:conversation:context:) -> stream` |
| Voice | `VoiceService` | `requestPermissions()`, `start()`, `stop()`, `transcribe()`, `speak()` |
| Memory | `MemoryStore` | `search(query:)`, `upsert(text:provenance:)`, `delete(item:)` |
| Documents | `DocumentService` | `importFile(url:)`, `search(query:)`, `remove(record:)` |
| Actions | `ActionService` | `preview(request:)`, `confirm(request:)` |
| Privacy | `PrivacyService` | `export() -> Data`, `erase()` |
| Persistence | `SwiftData` | `makeContainer(inMemory:)` |

All errors are typed (`RuntimeError`, `CocoaError`), no problem-details envelope needed for native. For web parity, the same error taxonomy (400/401/403/404/409/422) is used in service validations where applicable.
