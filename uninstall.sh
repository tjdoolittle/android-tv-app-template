#!/usr/bin/env bash
#
# Uninstall the app from a Google TV over ADB.
#
# Usage:
#   ./uninstall.sh <TV_IP>[:PORT]
#
set -euo pipefail

# TODO: keep this in sync with applicationId in app/build.gradle.kts
PKG="com.example.tvapp"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

command -v adb >/dev/null 2>&1 || { echo "ERROR: adb not found on PATH."; exit 1; }

TV_IP="${1:-}"
if [[ -z "$TV_IP" ]]; then read -rp "Enter your Google TV IP address: " TV_IP; fi
[[ -z "$TV_IP" ]] && { echo "ERROR: no IP given."; exit 1; }
if [[ "$TV_IP" == *:* ]]; then TARGET="$TV_IP"; else TARGET="$TV_IP:5555"; fi

echo "==> Connecting to $TARGET"
adb connect "$TARGET" >/dev/null
adb -s "$TARGET" get-state >/dev/null 2>&1 || { echo "ERROR: could not connect to $TARGET."; exit 1; }

echo "==> Uninstalling $PKG"
adb -s "$TARGET" uninstall "$PKG"

echo ""
echo "Done — uninstalled from $TARGET."
