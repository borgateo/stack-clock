#!/bin/sh
# Builds StackClock.app (universal: Apple silicon + Intel, macOS 13+).
# By default it also installs it in ~/Applications and launches it;
# pass --build-only to stop after the build.
set -e
cd "$(dirname "$0")"

APP=build/StackClock.app
BIN="$APP/Contents/MacOS/StackClock"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
cp Info.plist "$APP/Contents/Info.plist"

for arch in arm64 x86_64; do
    swiftc -O -swift-version 5 -target "$arch-apple-macos13" main.swift -o "build/StackClock-$arch"
done
lipo -create build/StackClock-arm64 build/StackClock-x86_64 -output "$BIN"
rm build/StackClock-arm64 build/StackClock-x86_64
codesign --force --sign - "$APP"
echo "Built $APP"

[ "$1" = "--build-only" ] && exit 0

# Quit the running copy and wait until it is really gone, or `open` would reuse it.
if pkill -x StackClock 2>/dev/null; then
    for _ in $(seq 50); do pgrep -x StackClock >/dev/null || break; sleep 0.1; done
fi

DEST="$HOME/Applications/StackClock.app"
mkdir -p "$HOME/Applications"
rm -rf "$DEST"
cp -R "$APP" "$DEST"
open "$DEST"
echo "Installed in $DEST"
