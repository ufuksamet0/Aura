#!/usr/bin/env bash
set -euo pipefail
TASK_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$TASK_ROOT"
MODE="${1:-run}"
pkill -x AuraMac >/dev/null 2>&1 || true
xcodegen generate
xcodebuild -project Aura.xcodeproj -scheme AuraMac -destination 'platform=macOS' -derivedDataPath .build/mac CODE_SIGNING_ALLOWED=NO build
TASK_APP="$TASK_ROOT/.build/mac/Build/Products/Debug/AuraMac.app"
case "$MODE" in
 run) open -n "$TASK_APP" ;;
 --verify) open -n "$TASK_APP"; sleep 1; pgrep -x AuraMac >/dev/null ;;
 --debug) lldb -- "$TASK_APP/Contents/MacOS/AuraMac" ;;
 --logs) open -n "$TASK_APP"; /usr/bin/log stream --info --style compact --predicate 'process == "AuraMac"' ;;
 --telemetry) open -n "$TASK_APP"; /usr/bin/log stream --info --style compact --predicate 'subsystem == "com.example.aura.mac"' ;;
 *) echo 'Usage: build_and_run.sh [run|--verify|--debug|--logs|--telemetry]' >&2; exit 2 ;;
esac
