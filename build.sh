#!/bin/bash
# Builds Giddyup.app. Run with --install to copy it to /Applications and open it.
set -euo pipefail
cd "$(dirname "$0")"

APP="Giddyup.app"
echo "🏇 Building Giddyup..."
swift build -c release
BIN_DIR="$(swift build -c release --show-bin-path)"

rm -rf "build/$APP"
mkdir -p "build/$APP/Contents/MacOS" "build/$APP/Contents/Resources"
cp "$BIN_DIR/Giddyup" "build/$APP/Contents/MacOS/Giddyup"
cp Resources/Info.plist "build/$APP/Contents/Info.plist"
cp Resources/whip.wav "build/$APP/Contents/Resources/whip.wav"
codesign --force --deep --sign - "build/$APP"
echo "✅ Built build/$APP"

if [[ "${1:-}" == "--install" ]]; then
  pkill -x Giddyup 2>/dev/null || true
  rm -rf "/Applications/$APP"
  cp -R "build/$APP" /Applications/
  open "/Applications/$APP"
  echo "✅ Installed to /Applications and opened. Look for the rabbit icon in your menu bar."
fi
