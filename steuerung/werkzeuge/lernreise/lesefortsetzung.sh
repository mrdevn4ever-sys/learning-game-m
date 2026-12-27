#!/usr/bin/env bash
# Getrennte Prozesse. Ausschliesslich temporäre Testdaten aus dem alten Modell.
set -euo pipefail
cd "$(dirname "$0")/../../.."
ordner="$(mktemp -d)"
trap 'rm -rf "$ordner"' EXIT
mkdir "$ordner/hefte"
git --no-replace-objects show 22cfeab6fc4e7067ba5c12b9f05ec29b59d68a0d:produkt/Packages/Sources/TaskEngine/Leseprobe.swift > "$ordner/Alt.swift"
python3 -I -B - "$ordner/Alt.swift" <<'PY'
from pathlib import Path
import hashlib
import sys

if hashlib.sha256(Path(sys.argv[1]).read_bytes()).hexdigest() != "015c4fd9c3b2d33ac2b7338a9f32878fb05efc8acac86ffcddafc2200fe70739":
    raise SystemExit("Unerwartete Ausgangsversion der Leseprobe")
PY
opts=(--package-path produkt/Packages --scratch-path "$ordner/build" --jobs 4)
swift build "${opts[@]}" --target TaskEngine
b="$(swift build "${opts[@]}" --show-bin-path)"
for stand in vorher nachher; do
    if [[ "$stand" == vorher ]]; then
        args=(-D VORHER "$ordner/Alt.swift")
    else
        args=("$b"/TaskEngine.build/*.swift.o)
    fi
    swiftc -parse-as-library -swift-version 6 -I "$b/Modules" \
        steuerung/werkzeuge/lernreise/Lesefortsetzung.swift "${args[@]}" \
        "$b"/{CoreDomain,ObservationLog}.build/*.swift.o -o "$ordner/$stand"
    "$ordner/$stand" "$ordner/hefte"
done
