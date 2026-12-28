#!/usr/bin/env bash
# Aufruf im vollständigen Git-Arbeitsbaum. Kein Zugriff auf App- oder Profildaten.
set -euo pipefail
root="$(cd "$(dirname "$0")/../../.." && pwd)"
cd "$root"
basis="$(mktemp -d)"
trap 'rm -rf "$basis"' EXIT
mkdir "$basis/hefte" "$basis/alt"
git --no-replace-objects archive ebc4019c29bfb94fe2917785cf70d4398e988b3c produkt/Packages |
    tar -x -C "$basis/alt"
for stand in alt neu; do
    flags=()
    paket="$root/produkt/Packages"
    if [[ $stand == alt ]]; then
        paket="$basis/alt/produkt/Packages"
        flags=(-D VORHER)
    fi
    opts=(--package-path "$paket" --scratch-path "$basis/build-$stand" --jobs 4)
    swift build "${opts[@]}" --target TaskEngine
    b="$(swift build "${opts[@]}" --show-bin-path)"
    swiftc -swift-version 6 ${flags[@]+"${flags[@]}"} -I "$b/Modules" \
        steuerung/werkzeuge/lernreise/Heftwechsel.swift \
        "$b"/{CoreDomain,TaskEngine,ObservationLog}.build/*.swift.o -o "$basis/lesen-$stand"
    "$basis/lesen-$stand" "$basis/hefte"
done
