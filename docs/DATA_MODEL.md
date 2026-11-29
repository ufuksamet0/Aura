# DATA_MODEL — Aura (SwiftData)

| Entity | Fields | PK | Notes |
|---|---|---|---|
| Conversation | id:UUID, title:String, createdAt:Date, messages:[Message] cascade, isLocal:Bool | id | owner = device |
| Message | id:UUID, role:String, content:String, createdAt:Date, isCloud:Bool, sources:[String], conversation? | id | immutable once created |
| MemoryItem | id:UUID, text:String, provenance:String, createdAt:Date, isLocal:Bool | id | FTS via SwiftData predicate |
| DocumentRecord | id:UUID, name:String, size:Int, checksum:String, createdAt:Date | id | security-scoped URL, SHA256 |
| ModelRecord | id:UUID, name:String, quantization:String, sizeMB:Int, checksum:String, isLoaded:Bool, createdAt:Date | id | checksum verified on load |
| InferenceRun | id:UUID, modelId:UUID?, prompt:String, output:String, durationMs:Int, createdAt:Date | id | append-only |

Indexes: `Message.conversation`, `MemoryItem.text` (FTS), `DocumentRecord.name`. Retention: user-deletable, no auto-expire. Migrations: SwiftData lightweight, versioned via `ModelContainer` config.
