#!/usr/bin/env bash
# Aufruf im vollständigen Git-Arbeitsbaum. Kein Zugriff auf App- oder Profildaten.
set -euo pipefail
root="$(cd "$(dirname "$0")/../../.." && pwd)"
cd "$root"
basis="$(mktemp -d)"
trap 'rm -rf "$basis"' EXIT
mkdir "$basis/alt"
git --no-replace-objects archive b3dab4432992cb484b863e6e6711cfc807868ba2 produkt/Packages |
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
        steuerung/werkzeuge/lernreise/abstand/Probe.swift \
        "$b"/{CoreDomain,TaskEngine,ObservationLog}.build/*.swift.o -o "$basis/lesen-$stand"
    echo "ABSTAND-V1 $stand"
    "$basis/lesen-$stand" | tee "$basis/protokoll-$stand"
done
grep -qx 'KARTEN-V1 40 24' "$basis/protokoll-alt"
grep -qx 'KANTONE-V1 48 24' "$basis/protokoll-alt"
grep -qx 'KARTEN-V1 40 0' "$basis/protokoll-neu"
grep -qx 'KANTONE-V1 48 0' "$basis/protokoll-neu"
