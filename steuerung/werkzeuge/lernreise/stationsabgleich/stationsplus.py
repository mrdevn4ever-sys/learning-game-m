"""Prüfe die veröffentlichten Übergänge aus den beiden Stationsregistern."""
import csv
import json
import sys
from collections import Counter, defaultdict
from pathlib import Path


def zeilen(basis, name):
    with (basis / (name + ".tsv")).open(encoding="utf-8", newline="") as stream:
        return list(csv.reader(stream, delimiter="\t"))


def erwartet(app):
    pfad = app / "docs/lehrplan"
    ziele = defaultdict(list)
    stationen = {}
    for k in ["BE", "LU"]:
        daten = zeilen(pfad, "stufen-" + k)[1:]
        if len(daten) != 1281:
            raise ValueError("Registerlänge")
        for row in daten:
            key = k, row[14], row[1]
            if key in stationen or row[0] != k or not row[15]:
                raise ValueError("Station")
            stationen[key] = row[15], row[7], row[6]
    for row in zeilen(pfad, "tageswege")[1:]:
        ziele[row[0], row[1], row[6]].append("kurz-" + row[3])
    for row in zeilen(pfad, "satzbau")[1:]:
        ziele[row[0], row[2], row[3]].extend(("satz", "wort-schreiben", "wort-verstehen"))
    for row in zeilen(pfad, "forscherfaelle")[1:]:
        ziele[row[0], row[1], row[3]].append("spur-" + row[4])
    swift = app / "produkt/Packages/Sources/TaskEngine/ForscherfallInhalt.swift"
    fälle = json.loads(swift.read_text(encoding="utf-8").split('"""')[1])
    for k in ["LU", "BE"]:
        for name in ("mathepaare", "deutschpaare"):
            for row in zeilen(pfad, name)[1:]:
                ziele[k, row[1], row[0]].append("paar")
        for fall in fälle:
            key = k, str(fall["klasse"]), fall["code"]
            if key in stationen:
                ziele[key].append("spur-" + fall["id"])
    ausgabe = set()
    kategorien = Counter()
    for key, liste in ziele.items():
        titel, blatt, quelle = stationen[key]
        for ziel in liste:
            ausgabe.add((*key, titel, ziel, blatt, quelle))
            kategorien[ziel.split("-")[0]] += 1
    if kategorien != {"paar": 658, "kurz": 285, "wort": 496, "satz": 248, "spur": 172}:
        raise ValueError(kategorien)
    if len(ziele) != 1258 or len(ausgabe) != 1859:
        raise ValueError("Umfang")
    ohne = {(*key, *info) for key, info in stationen.items() if key not in ziele}
    if len(ohne) != 1304 or len({t[2] for t in ohne}) != 652:
        raise ValueError("Restmenge")
    return ausgabe, ohne


def prüfen(zeile, soll):
    if tuple(zeile) not in soll:
        raise ValueError("Übung, Klasse oder Quelle passt nicht zur Station")


def abgleich(liste, soll):
    if len(liste) != len(soll) or len(set(map(tuple, liste))) != len(liste):
        raise ValueError("Lücke oder Doppelbelegung")
    for row in liste:
        prüfen(row, soll)


def main(app, basis):
    soll, ohne = erwartet(app)
    spalten, *rest = zeilen(basis, "stationsplus-ohne")
    if spalten != ["Kanton", "Klasse", "Station", "Titel", "Blatt", "Quelle"]:
        raise ValueError("Spalten der Restliste")
    abgleich(rest, ohne)
    kopf, *daten = zeilen(basis, "stationsplus")
    if kopf != ["Kanton", "Klasse", "Station", "Titel", "Weiterüben", "Blatt", "Quelle"]:
        raise ValueError("Spalten")
    abgleich(daten, soll)
    n = 0
    for row in daten:
        for i, falsch in [(1, str(1 + int(row[1]) % 6)), (4, row[4] + "-fremd")]:
            probe = row.copy()
            probe[i] = falsch
            try:
                prüfen(probe, soll)
            except ValueError:
                n += 1
            else:
                raise ValueError("Falsche Verknüpfung nicht erkannt")
    for probe in [daten[1:], daten + [daten[0]], daten[:-1] + [daten[0]], [daten[0][:-1]] + daten[1:]]:
        try:
            abgleich(probe, soll)
        except ValueError:
            continue
        raise ValueError("Fehlerhafte Liste")
    print("STATIONSPLUS-V1", len({x[:3] for x in soll}), len(soll), n, 4)


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(__file__).resolve().parents[4] / "docs/lehrplan")
