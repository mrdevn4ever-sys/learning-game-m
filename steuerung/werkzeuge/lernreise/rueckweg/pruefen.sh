#!/usr/bin/env bash
# Ab Projektwurzel. Nur fünf Quelldateien werden kompiliert.
set -euo pipefail
test -d produkt/Packages/Sources/TaskEngine
arbeit=$(mktemp -d)
trap 'rm -rf -- "$arbeit"' EXIT
cat > "$arbeit/lesen.sh" <<'SCRIPT'
set -euo pipefail
swiftc --version
export LD_LIBRARY_PATH=/arbeit
swiftc -swift-version 6 -emit-library -emit-module -module-name CoreDomain /src/CoreDomain/Domain.swift -o libCoreDomain.so
swiftc -swift-version 6 -I . -L . -lCoreDomain -emit-library -emit-module -module-name ObservationLog /src/ObservationLog/{Event,EventLedger}.swift -o libObservationLog.so
swiftc -swift-version 6 -I . -L . -lCoreDomain -lObservationLog -emit-library -emit-module -module-name TaskEngine /src/TaskEngine/TaskEngine.swift -o libTaskEngine.so
swiftc -swift-version 6 -I . -L . -lCoreDomain -lObservationLog -lTaskEngine -emit-library -emit-module -module-name LearningEngine /src/LearningEngine/LearningEngine.swift -o libLearningEngine.so
swiftc -swift-version 6 -I . -L . -lCoreDomain -lObservationLog -lTaskEngine -lLearningEngine main.swift -o vergleich
./vergleich
SCRIPT
for fall in Herkunft Zeitfolge
do
    cp "steuerung/werkzeuge/lernreise/rueckweg/$fall.swift" "$arbeit/main.swift"
    docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp -e XDG_CACHE_HOME=/tmp/cache -e SWIFTPM_MODULECACHE_OVERRIDE=/tmp/clang -v "$PWD/produkt/Packages/Sources:/src:ro" -v "$arbeit:/arbeit" --workdir /arbeit --network none swift:6.2.1-noble@sha256:0e4716bd34384d22963a63afbdbc93be3129dfd0753185aa1ded27755abdcae8 bash lesen.sh
done
