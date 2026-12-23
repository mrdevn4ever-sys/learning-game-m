#!/usr/bin/env bash
# Vom Repository-Stamm aus ausführen. Nur temporäre Ausgaben ausserhalb des Repos.
set -eu
: "${CHNOBEL_RUNTIME:?Externes Arbeitsverzeichnis angeben}"
mkdir -p "$CHNOBEL_RUNTIME"
ordner=$(mktemp -d "$CHNOBEL_RUNTIME/reisemath.XXXXXXXX")
trap 'rm -f "$ordner/probe"; rmdir "$ordner"' EXIT
swiftc -O -parse-as-library -swift-version 6 \
    produkt/Packages/Sources/TaskEngine/Reisekarte.swift \
    produkt/Packages/Sources/TaskEngine/ReiseMathe.swift \
    produkt/werkzeuge/reisemath/Pruefung.swift -o "$ordner/probe"
"$ordner/probe"
