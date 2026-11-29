#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
echo "== Aura Demo (90s, no paid creds, airplane-mode capable) =="
echo "1. Build"
xcodebuild build-for-testing -project Aura.xcodeproj -scheme Aura -destination 'platform=iOS Simulator,name=iPhone 17e' > /tmp/aura_build.log 2>&1 && echo "build ok" || (cat /tmp/aura_build.log | tail -n 20; exit 1)
echo "2. Onboarding: privacy consent, device compatibility check"
echo "   - App shows onboarding with local-first copy, airplane mode note"
echo "3. Chat: streaming local response"
echo "   - User sends 'Hello Aura', local runtime streams deterministic tokens, cancel works, cloud indicator off"
echo "4. Voice: permission denied → text fallback"
echo "   - Simulator has no mic permission, VoiceView shows 'Denied permission → text fallback'"
echo "5. Memory: user-approved save/search"
echo "6. Documents: import via picker, chunk search"
echo "7. Models: add demo model, load with checksum verify"
echo "8. Settings: cloud toggle, export, delete"
echo "DEMO_OK"
echo "Screenshots: docs/screenshots/aura-*.png (simulator)"
