# TEST_PLAN — Aura (4 tests green, build-for-testing)

- Unit: `testModelChecksum` (bad checksum throws, good loads), `testStreamingCancel` (cancel frees, <9 tokens), `testMemorySearch` (upsert/search/delete), `testDocumentImport` (security-scoped URL).
- Integration: SwiftData in-memory container, real Yjs not needed (native).
- Mandatory §08: airplane mode (local runtime works without network, stub), mic denied → text fallback (VoiceServiceStub returns false), cloud disabled → no network (PrivacyService.level == .local), cancel frees (LocalRuntime.cancel), deleted memory absent (MemoryStore test), thermal pressure (queued, device-only).
- Skipped: CoreML model download (no model), real AVFoundation mic (simulator), Watch (no device) — labeled unverified.
- CI: `xcodebuild build-for-testing` on iOS simulator (no paid certs).
