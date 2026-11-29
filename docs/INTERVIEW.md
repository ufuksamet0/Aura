# Interview Q bank — Aura

1. Why local-first? (Privacy: default local, explicit cloud opt-in per PrivacyService; no raw prompts logged.)
2. How does checksum verify? (ModelRecord.checksum must be `sha256:`; LocalRuntime throws on mismatch, tested.)
3. How does cancel free resources? (LocalRuntime sets isCancelled, stream finishes with RuntimeError.cancelled, View resets isStreaming.)
4. Why text fallback on mic denied? (VoiceServiceStub.requestPermissions returns false on simulator; VoiceView shows fallback, no crash.)
5. Deleted memory absent? (MemoryStore.delete removes from SwiftData, search predicate excludes, tested.)
6. How to handle thermal pressure? (Queued: real model would reduce batch, stub just notes nominal; device test needed.)
7. Watch companion? (Stub: WatchConnectivity availability check, minimal data, labeled unverified without Watch hardware.)
8. What is honestly unverified? (Real MLX/llama.cpp, CoreML, AVFoundation mic, Watch hardware, battery/thermal on device, App Store signing.)
