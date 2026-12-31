#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
work="$(mktemp -d /private/tmp/GlassPanelTests.XXXXXXXX)"
echo "Work area: $work"
pkgutil --expand-full "$root/out/Squirrel-Liquid-Glass-1.1.2.2-universal.pkg" "$work/expanded"
fw="$work/expanded/Payload/Squirrel.app/Contents/Frameworks"
xcrun swiftc -swift-version 5 -enable-bare-slash-regex -parse-as-library \
    -module-cache-path "$work/modules" -import-objc-header sources/Squirrel-Bridging-Header.h \
    -I librime/src -I librime/include -L "$fw" -lrime.1 -Xlinker -rpath -Xlinker "$fw" \
    sources/{BridgingFunctions,GlassFirstLaunch,SquirrelTheme,SquirrelConfig,SquirrelView,SquirrelPanel}.swift \
    GlassTests/TestPanel.swift -o "$work/panel"
cd "$work"
"$work/panel"
