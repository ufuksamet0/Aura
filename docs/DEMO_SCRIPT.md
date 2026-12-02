# Demo script — Aura (90 seconds)

Unattended: `xcodebuild build-for-testing` → launch on iPhone 17 simulator → `DEMO_OK` (`docs/evidence/demo.log`). No paid creds, airplane-mode capable.

| t | Action | Expected |
|---|---|---|
| 0–10s | Onboarding: privacy + device compat | Continue → TabView |
| 10–35s | **Core:** Chat streaming local (cancel, retry, cloud off) | “Aura is local-first…” tokens, no cloud indicator |
| 35–50s | **Challenge:** Voice denied → text fallback | VoiceView shows fallback, TextField works |
| 50–65s | Memory: save “Aura is local” → search → delete | search finds 1, delete removes |
| 65–75s | Documents: import demo.txt → search | doc appears, checksum shown |
| 75–85s | Models: add demo → load (checksum ok) → Loaded badge | bad checksum throws |
| 85–90s | Settings: cloud toggle, export, delete | export JSON, erase wipes |

Screens: not included in this package yet (earlier captures were blank and removed).
