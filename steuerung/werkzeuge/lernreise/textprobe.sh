#!/usr/bin/env bash
# Aufruf im vollständigen Git-Arbeitsbaum. Kein Zugriff auf App- oder Profildaten.
set -euo pipefail
root="$(cd "$(dirname "$0")/../../.." && pwd)"
cd "$root"
basis="$(mktemp -d)"
trap 'rm -rf "$basis"' EXIT
mkdir "$basis/alt"
git --no-replace-objects archive 323deecb0348aaf1f95732f82c43cc8fc09c13cd produkt/Packages |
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
        steuerung/werkzeuge/lernreise/textprobe/Probe.swift \
        "$b"/{CoreDomain,TaskEngine,ObservationLog}.build/*.swift.o -o "$basis/lesen-$stand"
    echo "ANTWORTEN-V1 $stand"
    "$basis/lesen-$stand" | tee "$basis/protokoll-$stand"
done
grep -Fqx 'LESEN-V1 83 NJ?J?JJN?JJN?JN???N???N??N?NJ?J??N?J?NJ????N?N?NJ?NN?J?????NNNJ?NN?JNJ??JNJN??N?J??' "$basis/protokoll-alt"
grep -Fqx 'LESEN-V1 166 ??JJJN??J?NJJJ??JNN?N?J?J??JJ?J??JNNJ??JJNJNNJNNJ???NJN???JN????N???JNJJJN?J?JNNNNJ' "$basis/protokoll-alt"
grep -Fqx 'LESEN-V1 249 JJ???JN?N?J??NJNNJJJN??N??J?N??NJ?JJ?NJNNJ??J?JNNJ?J?JNN?JNN?N?NJN?JN?JN?NN?J?J?N?N' "$basis/protokoll-alt"
grep -Fqx 'HILFE-V1 249 73 249 249' "$basis/protokoll-alt"
grep -Fqx 'LESEN-V1 83 NJJJJJJNJJJNJJNJJJNJJJNJJN-NJJJJJNJJJNJJJJJNJN-NJJNNJJJJ-JJNNNJJNNJJNJJJJNJNJJN-JJJ' "$basis/protokoll-neu"
grep -Fqx 'LESEN-V1 166 JJJJJNJJJJNJJJJJJNNJNJJJJJJJJJJJJJNNJJJJJNJNNJNNJJJ-NJNJJJJNJJJJNJJJJNJJJNJJJJNNNNJ' "$basis/protokoll-neu"
grep -Fqx 'LESEN-V1 249 JJJ-JJNJNJJJJNJNNJJJNJJN-JJJNJJNJJJJJNJNNJJ-JJJNNJJJJJNNJJNNJNJNJNJJNJJNJNNJJ-JJNJN' "$basis/protokoll-neu"
grep -Fqx 'HILFE-V1 249 73 249 249' "$basis/protokoll-neu"
