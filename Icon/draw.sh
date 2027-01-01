#!/bin/sh
set -e
cd "$(dirname "$0")/.."
mkdir -p build/AppIcon.iconset
swift Icon/draw.swift build/AppIcon.iconset
iconutil -c icns build/AppIcon.iconset -o Icon/AppIcon.icns
cp build/AppIcon.iconset/icon_256x256@2x.png Icon/icon.png
