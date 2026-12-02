# Aura — Privacy-first native Apple personal AI assistant

Local-first SwiftUI app with SwiftData, Keychain, deterministic stub runtime (no model download required). Privacy: default local, cloud opt-in per message.

![Onboarding on iPhone 17 Pro Max simulator](docs/screenshots/onboarding-iphone17promax.png)

> Screenshot note: the capture above is a real simulator frame (`xcrun simctl io booted screenshot`, iPhone 17 Pro Max, iOS 27.0) of the shipped onboarding screen, 1320×2868. Only this one screen is captured; chat, voice and memory screens have no verified capture yet.

## Architecture
```mermaid
flowchart LR
  UI[SwiftUI: Onboarding/Chat/Voice/Memory/Docs/Models/Settings] --> VM[ViewModels]
  VM --> SVC[Services: Runtime/Chat/Voice/Memory/Doc/Action/Privacy]
  SVC --> PERSIST[SwiftData: Conversation/Message/Memory/Document + SQLite FTS]
  SVC --> HW[AVFoundation/Speech/CoreML (device) / stub (sim)]
```

## Prerequisites
- Xcode 27.0, iOS 17.0, macOS 27.2, Apple M2 (simulator)
- `xcodegen` (`brew install xcodegen`)

## Quick start
```bash
xcodegen generate
xcodebuild -project Aura.xcodeproj -scheme Aura -destination 'platform=iOS Simulator,name=iPhone 17e' build
xcodebuild test -project Aura.xcodeproj -scheme Aura -destination 'platform=iOS Simulator,name=iPhone 17e'
# run demo (90s, no paid creds, airplane-mode)
bash scripts/demo.sh  # → DEMO_OK
```

## Demo workflow
1. Onboarding (privacy + device check) → Continue
2. Chat streaming local (80ms first token, cancel, cloud off)
3. Voice denied → text fallback
4. Memory save/search/delete
5. Documents import + search
6. Models add/load (checksum)
7. Settings cloud toggle, export/delete

Evidence: `docs/evidence/demo.log`, `bench.json`, onboarding screenshot in `docs/screenshots/` (see the note at the top).

## Configuration
- `hasOnboarded` in UserDefaults, `cloudEnabled` in AppStorage, `ModelRecord.checksum` verified on load.

## Tests
`xcodebuild test` → 4 tests green (model checksum, streaming cancel, memory search, doc import). Simulator only.

## Limitations
Stub runtime (no real model), no Watch hardware, no battery/thermal on device, no App Store, simulator only, in-memory store (PG queued).

## License
MIT — Aura portfolio project.
