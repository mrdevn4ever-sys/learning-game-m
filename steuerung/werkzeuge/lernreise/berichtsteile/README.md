# Berichtsbereiche gemeinsam und einzeln prüfen

[Prüfstand](../../../../docs/lehrplan/elternbericht.md) · [Vergleichslauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52273484425/job/161655943264)

Die offene Probe benutzt ausschliesslich synthetische Daten. Die 14 Bereiche stammen aus den einzeln aufgebauten Heften. Für ein zweites, gemeinsames Bildprofil werden dieselben Aktionen mit denselben Zeitangaben wiederholt. Die Probe prüft auch, dass sich für jede nichtleere Auswahl ein zusätzlicher oder fehlender Abschnitt erkennen lässt. Die Inhalte der Berichte erscheinen nicht im Protokoll.

## Ausführung

Im Projektstamm mit Bash und Swift 6.2.1 unter Linux ausführen. Das Paketverzeichnis muss zum [geprüften Commit](https://github.com/mrdevn4ever-sys/learning-game-m/commit/b23fde24c7c371da6f4469df4a14d8676ac5cde6) passen. Der Git-Objektname der unveränderten Probe lautet `01499406ddc2e738df8d3fcf255cfb45e04cf934`. Ohne Optimierung bauen, damit jede Vorbedingung ausgeführt wird.

```bash
set -euo pipefail
basis="$(mktemp -d)"
trap 'rm -rf "$basis"' EXIT
cp steuerung/werkzeuge/lernreise/berichtsteile/Probe.swift "$basis/Probe.swift"
echo "PROBE-V1 $(git hash-object "$basis/Probe.swift")"
opts=(--package-path "$PWD/produkt/Packages" --scratch-path "$basis/build" --jobs 4)
swift build "${opts[@]}" --target TaskEngine
b="$(swift build "${opts[@]}" --show-bin-path)"
swiftc -swift-version 6 -I "$b/Modules" "$basis/Probe.swift" "$b"/{CoreDomain,TaskEngine,ObservationLog}.build/*.swift.o -o "$basis/auswahl"
"$basis/auswahl" | tee "$basis/protokoll"
grep -qx "AUSWAHL-V1 14 16384 1 16383 114688 114688 16383" "$basis/protokoll"
```

Die sieben Zahlen bezeichnen die 14 Bereiche, 16’384 Auswahlen, eine leere Auswahl, 16’383 Textvergleiche, 114’688 gewünschte und 114’688 ausgeschlossene Bereichszuordnungen sowie 16’383 veränderte Vergleichstexte. Die leere Auswahl muss ohne Datei bleiben. Die Probe belegt weder die Verarbeitung durch den iPad-Dateidialog noch die fachliche Richtigkeit der gemeinsamen Textbausteine.
