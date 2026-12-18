#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
if [[ "$(uname -s)" != Darwin ]]; then
    echo "DFU Assistent needs macOS." >&2
    exit 1
fi
if ! xcode-select -p >/dev/null 2>&1 || ! xcrun --find swiftc >/dev/null 2>&1; then
    echo "Install the Command Line Tools with xcode-select --install and run this script again." >&2
    exit 1
fi
out="$PWD/build"
tmp="$(mktemp -d "${TMPDIR:-/tmp}/DFUAssistent.XXXXXXXX")"
trap 'rm -rf -- "$tmp"' EXIT
arch="$(uname -m)"
flags=(-swift-version 5 -target "$arch-apple-macos14.0" -module-cache-path "$out/ModuleCache")
mkdir -p "$out/ModuleCache"

echo '1/3  Checking USB detection, timing and translations...'
swiftc "${flags[@]}" Sources/{Localization,IPhoneModel,USB,Timing}.swift Tests/main.swift -o "$tmp/Tests"
"$tmp/Tests" "$PWD/Resources"
if [[ "${1:-}" == "--test" ]]; then exit 0; fi

echo "2/3  Building DFU Assistent for ${arch}..."
app="$tmp/DFU Assistent.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
plutil -lint Info.plist
cp Info.plist "$app/Contents/"
cp LICENSE "$app/Contents/Resources/LICENSE.txt"
cp -R Resources/*.lproj "$app/Contents/Resources/"
swiftc "${flags[@]}" Tools/Icon.swift -o "$tmp/Icon"
"$tmp/Icon" "$app/Contents/Resources/AppIcon.icns"
swiftc "${flags[@]}" -O -whole-module-optimization -module-name DFUAssistent Sources/*.swift -o "$app/Contents/MacOS/DFU Assistent"

echo '3/3  Signing locally and verifying the app...'
codesign --force --sign - --timestamp=none "$app"
codesign --verify --strict --verbose "$app"
target="$out/DFU Assistent.app"
if [[ -e "$target" ]]; then
    if [[ -L "$target" || ! -d "$target" || "$(plutil -extract CFBundleIdentifier raw "$target/Contents/Info.plist" 2>/dev/null)" != "local.dfuassistent" ]]; then
        echo "Unexpected item at $target. Move it before building again." >&2
        exit 1
    fi
    mv "$target" "$tmp/previous.app"
fi
mv "$app" "$target"
printf 'Ready at %s\n' "$target"
