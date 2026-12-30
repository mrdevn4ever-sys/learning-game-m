#!/usr/bin/env bash
# Aus dem Paketordner aufrufen. Ein frischer Ausgabeordner pro Lauf.
set -euo pipefail
ziel=${1:?Ausgabeordner fehlt}
test -d "$ziel"
test ! -e "$ziel/pakete"
test ! -e "$ziel/gesamt.xml"
test ! -e "$ziel/gesamt-swift-testing.xml"
gemeinsam=(--package-path . --scratch-path "$ziel/pakete" --jobs 4)
swift build --build-tests "${gemeinsam[@]}"
swift test "${gemeinsam[@]}" --skip-build --enable-xctest --disable-swift-testing --parallel --num-workers 1 --xunit-output "$ziel/gesamt.xml"
test -s "$ziel/gesamt.xml"
test ! -e "$ziel/gesamt-swift-testing.xml"
swift test "${gemeinsam[@]}" --skip-build --disable-xctest --enable-swift-testing --no-parallel --xunit-output "$ziel/gesamt-swift-testing.xml"
test -s "$ziel/gesamt-swift-testing.xml"
