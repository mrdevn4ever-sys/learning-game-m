#!/usr/bin/env bash
# Aufruf im vollständigen Git-Arbeitsbaum. Kein Zugriff auf App- oder Profildaten.
set -euo pipefail
root="$(cd "$(dirname "$0")/../../.." && pwd)"
cd "$root"
basis="$(mktemp -d)"
trap 'rm -rf "$basis"' EXIT
mkdir "$basis/alt"
git --no-replace-objects archive ca10299af3fb08d078a3a271890c3bb161841e20 produkt/Packages |
    tar -x -C "$basis/alt"
for stand in alt neu; do
    paket="$root/produkt/Packages"
    if [[ $stand == alt ]]; then
        paket="$basis/alt/produkt/Packages"
    fi
    opts=(--package-path "$paket" --scratch-path "$basis/build-$stand" --jobs 4)
    swift build "${opts[@]}" --target TaskEngine
    b="$(swift build "${opts[@]}" --show-bin-path)"
    swiftc -swift-version 6 -I "$b/Modules" \
        steuerung/werkzeuge/lernreise/fristen/Probe.swift \
        "$b"/{CoreDomain,TaskEngine,ObservationLog}.build/*.swift.o -o "$basis/lesen-$stand"
    echo "PAKET-V1 $stand"
    "$basis/lesen-$stand" | tee "$basis/protokoll-$stand"
done
grep -Eq '^FRISTEN-V1 285 [0-9]+ [0-9]+ 1995 [1-9][0-9]*$' "$basis/protokoll-alt"
grep -Eq '^FRISTEN-V1 285 [0-9]+ [0-9]+ 1995 0$' "$basis/protokoll-neu"
