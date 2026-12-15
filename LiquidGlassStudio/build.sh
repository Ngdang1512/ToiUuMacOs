#!/bin/zsh
set -e
cd "$(dirname "$0")"
APP=build/LiquidGlassStudio.app
rm -rf build
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

swiftc -O -swift-version 5 -target x86_64-apple-macos12.0 \
  -o "$APP/Contents/MacOS/LiquidGlassStudio" main.swift

cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleIdentifier</key><string>local.liquidglassstudio</string>
  <key>CFBundleName</key><string>LiquidGlassStudio</string>
  <key>CFBundleDisplayName</key><string>LiquidGlassStudio</string>
  <key>CFBundleExecutable</key><string>LiquidGlassStudio</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSMinimumSystemVersion</key><string>12.0</string>
  <key>LSUIElement</key><true/>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST

echo "APPL????" > "$APP/Contents/PkgInfo"
/usr/libexec/PlistBuddy -c "Add :CFBundleIconName string AppIcon" "$APP/Contents/Info.plist" >/dev/null 2>&1 || true

codesign --force --deep --sign - "$APP" >/dev/null 2>&1 || true

if [[ "${NO_INSTALL:-0}" != "1" ]]; then
  mkdir -p ~/Applications
  rm -rf ~/Applications/LiquidGlassStudio.app
  cp -R "$APP" ~/Applications/LiquidGlassStudio.app
  echo "Đã cài: ~/Applications/LiquidGlassStudio.app"
fi
echo "Đã build: $APP"
