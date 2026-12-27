#!/usr/bin/env bash
# Linux mit Swift 6.2, nur temporäre Ausgaben im eigenen Arbeitsordner.
set -eu
cd "$(dirname "$0")/../../.."
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
swift build --package-path produkt/Packages --scratch-path "$temp/build" --target TaskEngine --jobs 4
swift build --package-path produkt/Packages --scratch-path "$temp/build" --target RecognitionKit --jobs 4
b="$temp/build/debug"
swiftc -swift-version 6 -I "$b/Modules" steuerung/werkzeuge/lernreise/Blattprobe.swift \
  "$b"/{InputKit,RecognitionKit,CoreDomain,ObservationLog,TaskEngine}.build/*.swift.o -o "$temp/probe"
"$temp/probe"
