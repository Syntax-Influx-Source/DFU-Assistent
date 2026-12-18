#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
bash build.sh
version="$(plutil -extract CFBundleShortVersionString raw Info.plist)"
file="DFU-Assistent-$version-macOS-$(uname -m).zip"
cd build
ditto -c -k --norsrc --keepParent 'DFU Assistent.app' "$file"
shasum -a 256 "$file" > "$file.sha256"
cat "$file.sha256"
