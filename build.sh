#!/bin/zsh
# Builds NoSleep.app in this folder.
set -e
cd "$(dirname "$0")"

APP=NoSleep.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"

swiftc -O NoSleep.swift -o "$APP/Contents/MacOS/NoSleep"

cat > "$APP/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>NoSleep</string>
  <key>CFBundleIdentifier</key><string>local.nosleep</string>
  <key>CFBundleExecutable</key><string>NoSleep</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleVersion</key><string>1.0</string>
  <key>LSMinimumSystemVersion</key><string>11.0</string>
  <key>LSUIElement</key><true/>
</dict>
</plist>
EOF

codesign --force --sign - "$APP" >/dev/null 2>&1 || true
echo "Built $(pwd)/$APP"
