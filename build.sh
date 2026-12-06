#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
APP="$ROOT/Nailong-macOS.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources/assets/laugh"
swiftc -target arm64-apple-macos12.0 "$ROOT/Pet.swift" "$ROOT/main.swift" -framework AppKit -framework QuartzCore -o "$APP/Contents/MacOS/Nailong"
cp "$ROOT/assets/nailong-atlas.png" "$ROOT/assets/idle-source.png" "$APP/Contents/Resources/assets/"
cp "$ROOT/assets/laugh/"frame-*.png "$APP/Contents/Resources/assets/laugh/"
cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>Nailong</string>
<key>CFBundleIdentifier</key><string>local.nailong.desktop-pet</string>
<key>CFBundleName</key><string>奶龙桌宠</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>LSMinimumSystemVersion</key><string>12.0</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
printf 'Built Apple Silicon app: %s\n' "$APP"