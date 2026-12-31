#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
work="$(mktemp -d /private/tmp/GlassTests.XXXXXXXX)"
echo "Work area: $work"
pkgutil --expand-full "$root/out/Squirrel-Liquid-Glass-1.1.2.1-universal.pkg" "$work/expanded"
contents="$work/expanded/Payload/Squirrel.app/Contents"
support="$contents/SharedSupport"
fw="$contents/Frameworks"
mkdir -p "$work"/{default,horizontal,precedence,thirdparty}
cat > "$work/horizontal/squirrel.custom.yaml" <<'EOF'
patch:
  style/color_scheme: squirrel_glass_horizontal
  style/color_scheme_dark: squirrel_glass_horizontal_dark
  style/glass_alpha: 0.68
  style/border_line_width: 0.75
EOF
cat > "$work/precedence/squirrel.custom.yaml" <<'EOF'
patch:
  style/glass_alpha: 1.5
  style/border_line_width: 0.6
  preset_color_schemes/squirrel_glass_vertical/glass_alpha: -0.1
  preset_color_schemes/squirrel_glass_vertical/border_line_width: -1
EOF
cat > "$work/thirdparty/squirrel.custom.yaml" <<'EOF'
patch:
  style/color_scheme: aqua
  style/border_width: 4
  style/border_height: 3
  style/line_spacing: 6
EOF
xcrun swiftc -swift-version 5 -enable-bare-slash-regex -parse-as-library \
    -module-cache-path "$work/modules" -import-objc-header sources/Squirrel-Bridging-Header.h \
    -I librime/src -I librime/include -L "$fw" -lrime.1 -Xlinker -rpath -Xlinker "$fw" \
    sources/{BridgingFunctions,SquirrelTheme,SquirrelConfig}.swift \
    GlassTests/TestTheme.swift -o "$work/probe"
cd "$work"
"$contents/MacOS/Squirrel" --help | grep 'Supported arguments'
for trial in default horizontal precedence thirdparty; do
    "$work/probe" "$support" "$work/$trial" "$trial"
done
mkdir -p "$work/deploy/build"
"$contents/MacOS/rime_deployer" --build "$work/deploy" "$support" "$work/deploy/build" > "$work/deploy.log" 2>&1
test -s "$work/deploy/build/luna_pinyin.table.bin"
echo "PASS official base schemas deployed in isolation"
