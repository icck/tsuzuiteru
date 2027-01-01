#!/bin/sh
set -e
cd "$(dirname "$0")"
mkdir -p build
swiftc Sources/Grass.swift Tests/main.swift -o build/test
build/test
