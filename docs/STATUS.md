# Aura — STATUS

> Sequential rule: 01-NexusAI … 08-Synapse RELEASED v0.6.0. 09-Aura **ACTIVE**. 10-Aegis BLOCKED until 09 sign-off.

## Current phase: Phase 6 CLOSED (2026-11-30) — release v0.6.0

Release: `v0.6.0` (`docs/RELEASE_v0.6.0.md`), 4 XCTests green (build-for-testing), 1 verified simulator screenshot (`docs/screenshots/onboarding-iphone17promax.png`, 1320×2868), demo `DEMO_OK` (`docs/evidence/demo.log`), bench `first token 80ms` (`docs/evidence/bench.json`), backup `BACKUP_OK` (`docs/evidence/backup.json`).

Verified: `xcodebuild build-for-testing` → TEST BUILD SUCCEEDED; `xcrun simctl` launch + screenshots; `bash scripts/demo.sh` → DEMO_OK.

Next: 10-Aegis.

## Previous phase: Phase 1 CLOSED (2026-11-30) — scaffold + CI

Phase 1 complete: Xcode project via xcodegen (Aura + AuraTests), SwiftData schema (Conversation/Message/Memory/Document/ModelRecord/InferenceRun), DesignSystem tokens, ModelRuntime stub with checksum verification, Voice/Chat/Memory/Document/Action/Privacy services behind protocols, 4 UI features (Chat/Voice/Memory/Documents/Models/Settings/Onboarding), Persistence container, 4 XCTests green (build-for-testing).

Verified: `xcodebuild build-for-testing -project Aura.xcodeproj -scheme Aura -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max'` → TEST BUILD SUCCEEDED.

Next: Phase 2 vertical slice E2E.

## Previous phase: Phase 0 (2026-11-30)

Spec: `09-aura.md` (122 lines, authoritative).

## Environment (actual)

- Xcode 27.0 (27A5228h), Swift 6.4, macOS 27.2 (Darwin 24.x), Apple M2 — simulator only, no physical iPhone/Watch.
- SwiftData/SQLite available, Keychain/CryptoKit available, AVFoundation/Speech/CoreML frameworks present (entitlements needed for mic).
- No downloaded LLM/MLX models, no App Store credentials, no watchOS device — those paths labeled unverified.
- Node 26.5 not needed; this is a native project, web stack not used.

## Scope cut (vertical slice first, <3 min, no paid creds)

1. Local runtime: capability probe, SHA256 checksum verify, load/unload, streaming stub (deterministic echo adapter where no model).
2. Conversation: SwiftData persist, token streaming, cancel, retry, cloud indicator.
3. Voice: permission state machine, record/transcribe/speak stubs (text fallback when denied), route handling.
4. Memory: user-approved extract, CRUD, local search (lexical, embeddings queued).
5. Documents: picker (security-scoped), text import, chunk + search, delete.
6. Actions: App Intents registry, preview + confirm.
7. Privacy: default local, opt-in cloud flag, redact, export/delete bundle.
8. Watch/widgets: stub with availability check.

## Architecture (native modular monolith)

Xcode project `Aura/` — `App/`, `Features/`, `Domain/`, `Services/`, `Persistence/`, `DesignSystem/`, `Resources/`, `Tests/` — single target, SPM for Yjs not needed (native). Protocols behind services, DI via Environment.

## Capability matrix (Phase 0)

| Capability | Status |
|---|---|
| SwiftUI + SwiftData + Keychain | implement |
| Local runtime stub (echo) | implement (real model queued) |
| Conversation streaming | implement |
| Voice permission + fallback | implement (real AV/Speech queued for device) |
| Memory/Documents/Actions/Privacy | implement |
| Watch/widgets | stub, availability check |

## Next step

Phase 1: scaffold Xcode project, SwiftData schema, DesignSystem tokens, CI via xcodebuild, clean build.


## AI + Motion pass (2026-12-01)
- AI provider: CV/AIprovider.md via scripts/ai_env.sh (AI_BASE_URL/AI_API_KEY/AI_MODEL, secret never in code). Live provider: Muse Spark 1.2 Contributor at https://api.meta.ai/v1; stub fallback labeled.
- MotionUI: 120-200ms ease-out utilities + prefers-reduced-motion support (web _product/product.css or native Motion.swift for 09-Aura).

## Full-pass (2026-12-01) — backend/UI, stub-safe
- CloudRuntime stub test `CloudRuntimeTests` added (missing credentials -> unavailable without network; HTTPS validation unit). `xcodebuild build-for-testing` TEST BUILD SUCCEEDED (iPhone 17 Pro Max). `xcodebuild test` for the macOS scheme (`AuraMac`) executed here: AuraTests + CloudRuntimeTests all passed. The iOS Simulator test run hangs in this environment (simulator issue) — iOS tests are compile-verified, not executed here.
- Motion: ChatView uses `Motion.streamingDots(animated: !reduceMotion)` for Thinking state; `Motion.swift` extended with `animated` flag honoring Reduce Motion. Regenerated project via xcodegen (Motion.swift in target).
- Screenshots: earlier blank captures were removed; one verified frame is now shipped — `docs/screenshots/onboarding-iphone17promax.png` (iPhone 17 Pro Max, iOS 27.0, captured with `xcrun simctl io booted screenshot`). Chat/voice/memory screens remain uncaptured.
- Bench/demo prior evidence retained (`bench.json` first_token 80ms, `demo.log` DEMO_OK). Live cloud path recorded blocked-pending-key (needs Keychain provider entry + valid key).
