#!/bin/bash
# Build in an isolated work tree. No privileges or input source changes.
set -euo pipefail
root="$(cd "$(dirname "$0")" && pwd)"
work="$(mktemp -d /private/tmp/SquirrelGlassBuild.XXXXXXXX)"
echo "Work area: $work"
mkdir -p "$work/project" "$work/stage" "$work/project/Frameworks"
cd "$root"
for f in Squirrel.xcodeproj sources data resources Rime.icon Assets.xcassets package scripts bin lib LICENSE.txt; do
    cp -R "$f" "$work/project/"
done
cp README.upstream.md "$work/project/README.md"
mkdir -p "$work/project/librime"
cp -R librime/include librime/src "$work/project/librime/"
cache="${GLASS_CACHE:-$work}"
mkdir -p "$cache"
cd "$cache"
fetch() {
    local file="$1" url="$2" digest="$3"
    if [[ ! -f "$file" ]]; then
        curl --fail --location --proto '=https' --retry 3 "$url" -o "$file"
    fi
    echo "$digest  $file" | shasum -a 256 --check
}
fetch 'Squirrel-1.1.2.pkg' 'https://github.com/rime/squirrel/releases/download/1.1.2/Squirrel-1.1.2.pkg' '614746013212937623d5bbab9901e9c43d1ec937aa32307d6b6092a05e308287'
fetch 'Sparkle-2.6.2.tar.xz' 'https://github.com/sparkle-project/Sparkle/releases/download/2.6.2/Sparkle-2.6.2.tar.xz' '2300a7dc2545a4968e54621b7f351d388ddf1a5cb49e79f6c99e9a09d826f5e8'
pkgutil --expand-full Squirrel-1.1.2.pkg "$work/stock"
tar -xJf Sparkle-2.6.2.tar.xz -C "$work/project/Frameworks" ./Sparkle.framework
stock="$work/stock/Payload/Squirrel.app/Contents"
cd "$work/project"
cp -R "$stock"/Frameworks/{librime.1.dylib,rime-plugins} lib/
cp -p "$stock"/MacOS/{rime-install,rime_deployer,rime_dict_manager} bin/
mkdir -p data/plum
cp -R "$stock"/SharedSupport/opencc data/
for f in "$stock"/SharedSupport/*; do
    if [[ -f "$f" && "${f##*/}" != 'squirrel.yaml' ]]; then cp -p "$f" data/plum/; fi
done
# The stock project reserves IDs 81/82 with a dummy schema. Remove it before adding official data files.
sed -i '' '/detenele\.schema\.yaml/d' Squirrel.xcodeproj/project.pbxproj
sed -i '' 's/^lastid=80$/lastid=82/' package/add_data_files
bash package/add_data_files
xcodebuild -project Squirrel.xcodeproj -scheme Squirrel -configuration Release \
    -destination 'generic/platform=macOS' -derivedDataPath "$work/derived" \
    ARCHS="arm64 x86_64" ONLY_ACTIVE_ARCH=NO COMPILER_INDEX_STORE_ENABLE=NO \
    CODE_SIGNING_ALLOWED=NO MACOSX_DEPLOYMENT_TARGET=13.0 build
app="$work/stage/Squirrel.app"
built="$work/derived/Build/Products/Release/Squirrel.app"
# Take only the rebuilt app. Supply the original signed, prebuilt runtime dependencies.
mkdir -p "$app/Contents"
cp -R "$built"/Contents/{Info.plist,MacOS,Resources,SharedSupport,PkgInfo} "$app/Contents/"
cp -R "$stock/Frameworks" "$app/Contents/"
cp -p "$stock"/MacOS/{rime-install,rime_dict_manager,rime_deployer} "$app/Contents/MacOS/"
install -m 644 "$root"/{LIQUID-GLASS-NOTICE,LICENSE-librime,LICENSE-Sparkle,THIRD-PARTY-NOTICES}.txt "$app/Contents/Resources/"
for file in "$app/Contents/MacOS/Squirrel" "$app/Contents/Frameworks/librime.1.dylib"; do
    for arch in x86_64 arm64; do
        lipo -archs "$file" | grep -qw "$arch"
    done
done
test "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$app/Contents/Info.plist")" = '1.1.2.2'
test "$(diff -qr "$stock/SharedSupport" "$app/Contents/SharedSupport" | grep -v '/squirrel.yaml and ' || true)" = ""
cmp data/squirrel.yaml "$app/Contents/SharedSupport/squirrel.yaml"
cmp "$root/scripts/postinstall" scripts/postinstall
bash -n scripts/postinstall
codesign --force --sign - --timestamp=none --entitlements resources/Squirrel.entitlements "$app"
codesign --verify --deep --strict --all-architectures --verbose=2 "$app"
out="$root/out"
mkdir -p "$out"
pkgbuild --info package/PackageInfo --root "$work/stage" --component-plist package/Squirrel-component.plist \
    --identifier im.rime.inputmethod.Squirrel --version 1.1.2.2 --install-location '/Library/Input Methods' \
    --scripts scripts --ownership recommended "$out/Squirrel-Liquid-Glass-1.1.2.2-universal.pkg"
echo "Package: $out/Squirrel-Liquid-Glass-1.1.2.2-universal.pkg"
