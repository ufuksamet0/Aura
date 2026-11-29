# ARCHITECTURE — Aura
```mermaid
flowchart LR
  UI[SwiftUI: Onboarding/Chat/Voice/Memory/Docs/Models/Settings/Watch] --> VM[ViewModels]
  VM --> SVC[Services: Runtime/Chat/Voice/Memory/Doc/Action/Privacy]
  SVC --> PERSIST[SwiftData: Conversation/Message/Memory/Document + SQLite FTS]
  SVC --> HW[AVFoundation/Speech/CoreML (device) / stub (sim)]
  SVC --> KEY[Keychain + CryptoKit]
```
Trust: on-device only by default; cloud opt-in per PrivacyPreference; all prompts stay local unless cloud allowed; Keychain for tokens; no network unless user toggles cloud.
Tradeoffs: stub runtime vs real MLX (no model in CI, deterministic echo for tests); SwiftData over SQLite direct (migrations, device-local); in-process vs XPC (single target).
