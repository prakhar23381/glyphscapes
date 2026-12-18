#!/bin/zsh
# Builds Shoreline.saver and Shoreline Wallpaper.app into ./build.
#   ./build.sh           build only
#   ./build.sh install   build, then install the saver to ~/Library/Screen Savers
#                        and the wallpaper app to ~/Applications
set -euo pipefail

ROOT=${0:A:h}
OUT=$ROOT/build
TARGET=arm64-apple-macos13.0

rm -rf "$OUT"
mkdir -p "$OUT"

# ---- screen saver ----
SAVER="$OUT/Shoreline.saver"
mkdir -p "$SAVER/Contents/MacOS" "$SAVER/Contents/Resources/web"
cp "$ROOT/saver/Info.plist" "$SAVER/Contents/"
cp "$ROOT/index.html" "$SAVER/Contents/Resources/web/"
for f in "$ROOT"/saver/thumbnail*.png(N); do cp "$f" "$SAVER/Contents/Resources/"; done
swiftc -O -module-name Shoreline -target $TARGET -emit-executable -Xlinker -bundle \
  -o "$SAVER/Contents/MacOS/Shoreline" "$ROOT/saver/ShorelineView.swift" \
  -framework ScreenSaver -framework WebKit
codesign --force --sign - "$SAVER"

# ---- wallpaper app ----
APP="$OUT/Shoreline Wallpaper.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources/web"
cp "$ROOT/wallpaper/Info.plist" "$APP/Contents/"
cp "$ROOT/index.html" "$APP/Contents/Resources/web/"
swiftc -O -module-name ShorelineWallpaper -target $TARGET \
  -o "$APP/Contents/MacOS/ShorelineWallpaper" "$ROOT/wallpaper/main.swift" \
  -framework AppKit -framework WebKit -framework ServiceManagement
codesign --force --sign - "$APP"

echo "built: $SAVER"
echo "built: $APP"

if [[ "${1:-}" == "install" ]]; then
  mkdir -p "$HOME/Library/Screen Savers" "$HOME/Applications"
  rm -rf "$HOME/Library/Screen Savers/Shoreline.saver" "$HOME/Applications/Shoreline Wallpaper.app"
  cp -R "$SAVER" "$HOME/Library/Screen Savers/"
  cp -R "$APP" "$HOME/Applications/"
  echo "installed: ~/Library/Screen Savers/Shoreline.saver"
  echo "installed: ~/Applications/Shoreline Wallpaper.app"
fi
