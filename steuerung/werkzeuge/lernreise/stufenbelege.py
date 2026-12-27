"""Beide Stufenlisten aus den gebauten App-Registern erzeugen und vergleichen."""
import argparse
import csv
from collections import Counter
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

ORT = Path(__file__).resolve().parent
ROOT = ORT.parents[2]
ZIEL = ROOT / "docs/lehrplan"
PAKETE = ROOT / "produkt/Packages"


def auswerten(datei, ort):
    with datei.open(encoding="utf-8") as f:
        daten = list(csv.DictReader(f, delimiter="\t"))
    if len(daten) != 1281 or len({z["Stufencode"] for z in daten}) != 1281:
        raise ValueError("Doppelte oder fehlende Stufe " + ort)
    for z in daten:
        if z["Kanton"] != ort or not z["Quelle"] or not z["PDF-Blatt"]:
            raise ValueError("Fundstelle " + z["Stufencode"])
        if (z["Station"] != "station-" + z["Stufencode"] + "-v1" or not z["Stationstitel"].strip()
                or z["Stationsklasse"] not in {"1", "2", "3", "4", "5", "6"}):
            raise ValueError("Fehlende oder unpassende Station " + z["Stufencode"])
        eintrag = any(z[k] for k in ("Grundregister", "Werkstatt", "Kapitel", "Medienlabor", "Station"))
        stand = "Teilbezug" if eintrag else "Nur Vorschlag" if z["Vorschlag"] else "Offen"
        if z["Zuordnung"] != stand:
            raise ValueError("Falsche Einordnung " + z["Stufencode"])
    return Counter(z["Zuordnung"] for z in daten)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--schreiben", action="store_true")
    parser.add_argument("--build", type=Path, help="Vorhandenes SwiftPM-Arbeitsverzeichnis")
    optionen = parser.parse_args()
    with TemporaryDirectory() as arbeitsordner:
        temp = Path(arbeitsordner)
        build = optionen.build or temp / "build"
        basis = ["swift", "build", "--package-path", str(PAKETE), "--scratch-path", str(build)]
        subprocess.run(basis + ["--target", "TaskEngine", "--jobs", "4"], check=True)
        b = Path(subprocess.check_output(basis + ["--show-bin-path"], text=True).strip())
        objekte = []
        for p in ("CoreDomain", "ObservationLog", "TaskEngine"):
            objekte.extend(sorted(str(f) for f in (b / (p + ".build")).glob("*.swift.o")))
        exe = temp / "stufen"
        subprocess.run(["swiftc", "-swift-version", "6", "-I", str(b / "Modules"),
                        str(ORT / "stufenbelege.swift"), *objekte, "-o", str(exe)], check=True)
        subprocess.run([str(exe), str(temp)], check=True)
        for ort in ("LU", "BE"):
            datei = temp / ("stufen-" + ort + ".tsv")
            ergebnis = auswerten(datei, ort)
            print(ort, dict(ergebnis))
            ziel = ZIEL / datei.name
            if optionen.schreiben:
                ziel.write_bytes(datei.read_bytes())
            if ziel.read_bytes() != datei.read_bytes():
                raise ValueError("Abweichende Fassung " + ziel.name)


if __name__ == "__main__":
    main()
