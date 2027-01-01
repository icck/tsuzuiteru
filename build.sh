#!/bin/sh
set -e
cd "$(dirname "$0")"
mkdir -p Tsuzuiteru.app/Contents/MacOS
cp Info.plist Tsuzuiteru.app/Contents/
swiftc -O -swift-version 6 -target "$(uname -m)-apple-macos13.0" Sources/*.swift -o Tsuzuiteru.app/Contents/MacOS/Tsuzuiteru
codesign --force --sign - Tsuzuiteru.app
