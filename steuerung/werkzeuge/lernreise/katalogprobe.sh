#!/usr/bin/env bash
# Im Projektstamm mit Docker und Python 3 starten. Keine Profildaten.
set -euo pipefail
test -f produkt/werkzeuge/lernreise/lernziele.swift
basis=$(mktemp -d)
trap 'rm -rf -- "$basis"' EXIT
docker run -i --rm --user "$(id -u):$(id -g)" -e HOME=/tmp -e XDG_CACHE_HOME=/tmp/cache -e SWIFTPM_MODULECACHE_OVERRIDE=/tmp/clang -v "$PWD:/code:ro" -v "$basis:/ausgabe" --workdir /code --network none swift:6.2.1-noble@sha256:0e4716bd34384d22963a63afbdbc93be3129dfd0753185aa1ded27755abdcae8 bash -s <<'ENDE'
set -euo pipefail
swift --version
opts=(--package-path /code/produkt/Packages --scratch-path /ausgabe/build --jobs 4)
swift build "${opts[@]}" --target TaskEngine
b="$(swift build "${opts[@]}" --show-bin-path)"
shopt -s failglob
swiftc -swift-version 6 -I "$b/Modules" produkt/werkzeuge/lernreise/lernziele.swift "$b"/{CoreDomain,ObservationLog,TaskEngine}.build/*.swift.o -o /ausgabe/aktive-wege
/ausgabe/aktive-wege > /ausgabe/aktiv.json
ENDE
PYTHONPATH=produkt/werkzeuge/lernreise python3 -B - "$basis/aktiv.json" <<'ENDE'
import json, sys, lernziele
from pathlib import Path
daten = json.loads(Path(sys.argv[1]).read_bytes(), object_pairs_hook=lernziele.eindeutig)
ergebnis = lernziele.prüfen(daten)
lernziele.gegenproben(daten)
ergebnis["erkannteGegenproben"] = 8
print(json.dumps(ergebnis, ensure_ascii=False, indent=2))
ENDE
python3 -B produkt/werkzeuge/lernreise/heimregister.py
