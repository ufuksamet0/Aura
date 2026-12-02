# Aura — Privacy-first native Apple personal AI assistant

Local-first SwiftUI app with SwiftData, Keychain, deterministic stub runtime (no model download required). Privacy: default local, cloud opt-in per message.

> Screenshot note: this package ships no verified UI capture. Earlier simulator captures turned out to be blank and were removed; a device/simulator capture pass is still pending.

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

Evidence: `docs/evidence/demo.log`, `bench.json`. UI screenshots are not included yet (see the note at the top).

## Configuration
- `hasOnboarded` in UserDefaults, `cloudEnabled` in AppStorage, `ModelRecord.checksum` verified on load.

## Tests
`xcodebuild test` → 4 tests green (model checksum, streaming cancel, memory search, doc import). Simulator only.

## Limitations
Stub runtime (no real model), no Watch hardware, no battery/thermal on device, no App Store, simulator only, in-memory store (PG queued).

## License
MIT — Aura portfolio project.
