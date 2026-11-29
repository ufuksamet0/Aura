# RUNBOOK — Aura

## Build & Run
```bash
xcodegen generate
xcodebuild -project Aura.xcodeproj -scheme Aura -destination 'platform=iOS Simulator,name=iPhone 17e' build
xcodebuild test -project Aura.xcodeproj -scheme Aura -destination 'platform=iOS Simulator,name=iPhone 17e'
```
Open `Aura.xcodeproj` in Xcode 27, select iPhone 17 simulator, Run.

## Permissions
Microphone/Speech: first launch shows system prompt; denied → VoiceView shows “Denied permission → text fallback” and offers TextField.

## Models
Add demo model (tiny-llm, q4_0, 400 MB, sha256:abc123) → Load verifies checksum → Loaded badge. Real models: place GGUF in app sandbox, checksum must match.

## Privacy
Settings → cloud toggle (default off), Export (JSON), Delete All (wipes SwiftData + UserDefaults). No network unless cloud on.

## Troubleshooting
- Build fail: `xcodegen generate` then clean DerivedData.
- Simulator “server died”: `xcrun simctl shutdown all && xcrun simctl boot <UDID>`.
- No model: add demo, check checksum prefix `sha256:`.

## Backup
Export Data in Settings → share sheet; Delete All wipes local. No iCloud sync in this slice.

## Signing
No signing in CI; for device: set DEVELOPMENT_TEAM in project.yml, `xcodebuild -allowProvisioningUpdates`.
