#!/usr/bin/env bash
set -euo pipefail

# Bootstraps the real PS3 Android emulator base (ARMSX3 = RPCS3 ARM64 Android port).
# Large clone; requires git and network.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
UPSTREAM_DIR="$ROOT/upstream"
REPO_URL="https://github.com/ARMSX2/ARMSX3.git"
TARGET="$UPSTREAM_DIR/ARMSX3"

mkdir -p "$UPSTREAM_DIR"

if [ -d "$TARGET/.git" ]; then
  echo "ARMSX3 already present at $TARGET"
  echo "To update: git -C '$TARGET' pull --ff-only"
  exit 0
fi

echo "Cloning ARMSX3 (GPL-2.0) into $TARGET ..."
echo "NOTE: this is a large repo (RPCS3-based)."
git clone --depth=1 "$REPO_URL" "$TARGET"

echo
echo "Done. Next: follow upstream/ARMSX3 build docs (Android SDK/NDK/CMake/Gradle)."
echo "Reminder: ARMSX3/RPCS3 code is GPL-2.0; keep attribution and license compliance."
