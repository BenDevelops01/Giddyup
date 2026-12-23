#!/bin/bash
# Builds Giddyup.app with plain swiftc (no Xcode project needed).
# Run with --install to copy it to /Applications and open it.
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT=$(pwd)
APP="$ROOT/build/Giddyup.app"

echo "🤠 Building Giddyup.app..."
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

echo "  ⚙️  Compiling Swift..."
swiftc Sources/WhipApp.swift \
    -o "$APP/Contents/MacOS/Giddyup" \
    -framework Cocoa \
    -framework AVFoundation \
    -framework CoreImage \
    -framework QuartzCore \
    -framework ServiceManagement \
    -O \
    -suppress-warnings

echo "  📦 Bundling resources..."
cp Resources/crack_*.wav "$APP/Contents/Resources/"
cp Resources/AppIcon.icns "$APP/Contents/Resources/"

cat > "$APP/Contents/Info.plist" << 'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>Giddyup</string>
    <key>CFBundleDisplayName</key>
    <string>Giddyup</string>
    <key>CFBundleIdentifier</key>
    <string>io.github.bendevelops01.giddyup</string>
    <key>CFBundleVersion</key>
    <string>1.4.0</string>
    <key>CFBundleShortVersionString</key>
    <string>1.4.0</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleExecutable</key>
    <string>Giddyup</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSHumanReadableCopyright</key>
    <string>MIT License. Based on Whip by Matěj Richter.</string>
    <key>NSAppleEventsUsageDescription</key>
    <string>Giddyup reads browser tab titles only in "Any AI App or Tab" mode, to tell when an AI chat is open.</string>
</dict>
</plist>
PLIST

# Ad-hoc sign so macOS treats it as one app (needed for Open at Login on Apple silicon)
codesign --force --deep --sign - "$APP"
echo "  ✅ Built: $APP"

if [[ "${1:-}" == "--install" ]]; then
  pkill -x Giddyup 2>/dev/null || true
  rm -rf "/Applications/Giddyup.app"
  cp -R "$APP" /Applications/
  open "/Applications/Giddyup.app"
  echo "  ✅ Installed to /Applications and opened. Look for the 🤠 in your menu bar, then open Claude."
fi
