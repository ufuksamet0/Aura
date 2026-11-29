# Aura — Privacy-first native Apple personal AI assistant

Local-first SwiftUI app with SwiftData, Keychain, deterministic stub runtime (no model download required). Privacy: default local, cloud opt-in.

## Quick start

```bash
xcodebuild -project Aura.xcodeproj -scheme Aura -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max' build
xcodebuild test -project Aura.xcodeproj -scheme Aura -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max'
```

First launch: Onboarding → Chat. See `docs/STATUS.md` for scope and honest limits.
