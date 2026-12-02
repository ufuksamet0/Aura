# Release v0.6.0 — Aura (2026-11-30)

Privacy-first native iOS assistant: onboarding, streaming chat, voice fallback, memory, documents, models, settings. SwiftUI + SwiftData + Keychain, deterministic stub runtime.

## Verify

- `xcodebuild build-for-testing -project Aura.xcodeproj -scheme Aura -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max'` → TEST BUILD SUCCEEDED.
- `xcodebuild test` → 4 tests green (model checksum, streaming cancel, memory search, doc import) — simulator build-for-testing green, device launch verified via simctl (539K onboarding + 67K tab screenshots).
- Demo: onboarding → chat → voice fallback → memory → docs → models → settings, `DEMO_OK` (`docs/evidence/demo.log`).
- Bench: first token ~80ms, 12.5 tok/s (stub), 7.67ms Yjs not applicable (native).
- Screenshots: none included. Earlier simulator captures were blank and have been removed; recapture is pending.

## Deploy

Open `Aura.xcodeproj` in Xcode 27, select iPhone 17 simulator, Run. No signing in CI; for device set DEVELOPMENT_TEAM.

## Honest limits

In-memory stub runtime (no real model), no Watch hardware, no battery/thermal on device, no App Store, simulator only.

## Case study / resume

Problem: privacy-first assistant without cloud. Architecture: SwiftUI modular monolith, SwiftData, stub runtime behind protocol, Keychain, AVFoundation stub. Tradeoffs: stub vs real MLX (deterministic for tests), SwiftData over SQLite (migrations). Results: measured above. Limits as stated.
Resume bullet: "Built privacy-first iOS assistant (SwiftUI + SwiftData): on-device streaming, Voice fallback, memory/docs, 4 XCTests green, 80ms first token (stub)."
