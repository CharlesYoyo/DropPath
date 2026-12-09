#!/bin/bash
# Builds dist/DropPath.app.
#   UNIVERSAL=1   build for both Apple silicon and Intel (needs full Xcode)
#   VERSION=1.2.3 stamp the app version (defaults to the value in Info.plist)
#   ZIP=1         also write dist/DropPath.zip for distribution
set -euo pipefail
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_DIR"
ARCH_FLAGS=()
if [[ "${UNIVERSAL:-0}" == "1" ]]; then
    ARCH_FLAGS=(--arch arm64 --arch x86_64)
fi
swift build -c release ${ARCH_FLAGS[@]+"${ARCH_FLAGS[@]}"}
BIN_DIR="$(swift build -c release ${ARCH_FLAGS[@]+"${ARCH_FLAGS[@]}"} --show-bin-path)"
APP_DIR="$PROJECT_DIR/dist/DropPath.app"
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"
cp "$BIN_DIR/DropPath" "$APP_DIR/Contents/MacOS/DropPath"
cp "$PROJECT_DIR/Resources/Info.plist" "$APP_DIR/Contents/Info.plist"
cp "$PROJECT_DIR/Resources/AppIcon.icns" "$APP_DIR/Contents/Resources/AppIcon.icns"
cp -R "$PROJECT_DIR"/Resources/*.lproj "$APP_DIR/Contents/Resources/"
if [[ -n "${VERSION:-}" ]]; then
    plutil -replace CFBundleShortVersionString -string "$VERSION" "$APP_DIR/Contents/Info.plist"
fi
codesign --force --sign - "$APP_DIR"
printf '已生成应用：%s（%s）\n' "$APP_DIR" "$(lipo -archs "$APP_DIR/Contents/MacOS/DropPath")"
if [[ "${ZIP:-0}" == "1" ]]; then
    ditto -c -k --keepParent "$APP_DIR" "$PROJECT_DIR/dist/DropPath.zip"
    printf '已生成压缩包：%s\n' "$PROJECT_DIR/dist/DropPath.zip"
fi
