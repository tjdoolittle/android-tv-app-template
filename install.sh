#!/usr/bin/env bash
#
# One-shot installer for an Android TV app.
# Connects to a Google TV over ADB, installs the debug APK (building it first if
# needed), and launches the app.
#
# Usage:
#   ./install.sh <TV_IP>[:PORT]
#   ./install.sh              # prompts for the IP
#
set -euo pipefail

# TODO: keep this in sync with applicationId in app/build.gradle.kts
PKG="com.example.tvapp"
APK="app/build/outputs/apk/debug/app-debug.apk"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

command -v adb >/dev/null 2>&1 || { echo "ERROR: adb not found on PATH."; exit 1; }

TV_IP="${1:-}"
if [[ -z "$TV_IP" ]]; then read -rp "Enter your Google TV IP address: " TV_IP; fi
[[ -z "$TV_IP" ]] && { echo "ERROR: no IP given."; exit 1; }
if [[ "$TV_IP" == *:* ]]; then TARGET="$TV_IP"; else TARGET="$TV_IP:5555"; fi

echo "==> Connecting to $TARGET"
adb connect "$TARGET" >/dev/null
if ! adb -s "$TARGET" get-state >/dev/null 2>&1; then
  echo "ERROR: could not connect to $TARGET (enable Network/Wireless debugging; pair first if wireless)."
  exit 1
fi

if [[ ! -f "$APK" ]]; then
  echo "==> APK not found — building debug APK"
  if [[ -x ./gradlew ]]; then ./gradlew assembleDebug
  elif command -v gradle >/dev/null 2>&1; then gradle assembleDebug
  else echo "ERROR: no ./gradlew or gradle found."; exit 1; fi
fi

echo "==> Installing $APK"
adb -s "$TARGET" install -r "$APK"

echo "==> Launching app"
adb -s "$TARGET" shell am start -n "$PKG/.MainActivity" >/dev/null 2>&1 || true

echo ""
echo "Done — installed and launched on $TARGET."
