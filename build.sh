#!/bin/zsh
# Build dist/AviaHelper.app (universal) + dist/AviaHelper.zip
set -euo pipefail
cd "${0:A:h}"

APP=dist/AviaHelper.app
rm -rf dist build && mkdir -p build "$APP/Contents/MacOS" "$APP/Contents/Resources"

echo "▸ tests"
swiftc -O Sources/Schedule.swift Tests/ScheduleTests.swift -o build/tests
build/tests

for arch in arm64 x86_64; do
  echo "▸ compile $arch"
  swiftc -O -swift-version 5 -target $arch-apple-macos13.0 Sources/*.swift -o build/AviaHelper-$arch
done
lipo -create build/AviaHelper-arm64 build/AviaHelper-x86_64 -output "$APP/Contents/MacOS/AviaHelper"

cp Info.plist "$APP/Contents/"
cp -R Resources/*.lproj "$APP/Contents/Resources/"
[[ -f Resources/AppIcon.icns ]] && cp Resources/AppIcon.icns "$APP/Contents/Resources/"

codesign --force --sign - "$APP"
ditto -c -k --keepParent "$APP" dist/AviaHelper.zip
echo "✓ $APP"
echo "✓ dist/AviaHelper.zip"
