#!/bin/sh
set -e
cd "$(dirname "$0")"
mkdir -p Tsuzuiteru.app/Contents/MacOS Tsuzuiteru.app/Contents/Resources
cp Info.plist Tsuzuiteru.app/Contents/
cp Icon/AppIcon.icns Tsuzuiteru.app/Contents/Resources/
swiftc -O -swift-version 6 -target "$(uname -m)-apple-macos13.0" Sources/*.swift -o Tsuzuiteru.app/Contents/MacOS/Tsuzuiteru
codesign --force --sign - Tsuzuiteru.app
