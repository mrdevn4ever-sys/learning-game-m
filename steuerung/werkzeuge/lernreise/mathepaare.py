"""Abgleich einer getrennten Produktquelle mit der lesbaren Mathematiktabelle."""
import argparse
import csv
import json
from pathlib import Path
import re


HIER = Path(__file__).resolve().parent
ZIEL = HIER.parents[2] / "docs/lehrplan/mathepaare.tsv"
KOPF = ["Code", "Klasse", "Bisherige Station", "Ziel der Vertiefung", "Rückfrage",
        "Aussagegrenze", "Passendes Tagesziel", "LU Zyklus", "LU Blatt", "BE Zyklus", "BE Blatt"]


def fordern(gilt, details):
    if not gilt:
        raise ValueError(details)


def einlesen(dateien, schlüssel):
    zeilen = [z for p in dateien for z in json.loads(p.read_text(encoding="utf-8"))]
    daten = {z[schlüssel]: z for z in zeilen}
    fordern(len(daten) == len(zeilen), "Doppelte Einträge")
    return daten


def tabelle(app):
    daten = app / "produkt/inhalte/lernreise"
    paare = einlesen([daten / f"mathepaar-{name}-v1.json" for name in ("zahlen", "formen", "daten")], "code")
    alt = einlesen([daten / f"{name}-v1.json" for name in
                   ("stationen-zahlen", "stationen-formen", "stationen-daten", "parallel-mathe")], "code")
    # Sprachen können in den beiden Kantonen verschiedene Stationen für dasselbe Ziel nutzen.
    wege = json.loads((daten / "tageswege-v1.json").read_text(encoding="utf-8"))
    mathe = [w for w in wege if w["code"].startswith("MA.")]
    tag = {w["ziel"]: w for w in mathe}
    fordern(len(tag) == len(mathe) == 18, "Mathematische Tageswege abweichend")
    fordern(len(paare) == 181 and set(paare) == set(alt), "Stationsliste inkonsistent")
    quelle = app / "produkt/Packages/Sources/TaskEngine/Mathevertiefung.swift"
    treffer = re.findall(r'case "(MA\.[^"]+)":\s+\("([^"]+)", "', quelle.read_text(encoding="utf-8"))
    anschluss = dict(treffer)
    fordern(len(anschluss) == len(treffer) == len(set(anschluss.values())) == 6, "Verknüpfungen abweichend")
    for c, ziel in anschluss.items():
        fordern(c in paare and tag[ziel]["code"] == c, ziel)
    with (HIER / "marken/sichtung.tsv").open(encoding="utf-8", newline="") as f:
        marken = [z for z in csv.DictReader(f, delimiter="\t") if z["Code"].startswith("MA.")]
    register = {}
    for m in marken:
        for buchstabe in sorted(set(m["Zyklus1"] + m["Zyklus2"])):
            key = (m["Kanton"], m["Code"] + "." + buchstabe)
            fordern(key not in register, key)
            zyklen = [str(i) for i in (1, 2) if buchstabe in m[f"Zyklus{i}"]]
            register[key] = [",".join(zyklen), m["Blatt"]]
    fordern(len(register) == 362, "Andere Anzahl Stufen")
    ergebnis = [KOPF]
    for c in sorted(paare):
        s, b = alt[c], paare[c]
        zeile = [c, str(s["klasse"]), s["titel"], b["ziel"], b["rueckfrage"], b["grenze"], anschluss.get(c, "")]
        for kanton in ("LU", "BE"):
            zeile.extend(register[kanton, c])
        fordern(all(not re.search(r"[\t\n\r]", wert) for wert in zeile), c)
        ergebnis.append(zeile)
    return "".join("\t".join(z) + "\n" for z in ergebnis)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("app", type=Path)
    parser.add_argument("--pruefen", action="store_true")
    args = parser.parse_args()
    text = tabelle(args.app)
    if args.pruefen:
        fordern(text.encode("utf-8") == ZIEL.read_bytes(), "Tabelle weicht ab")
        print("181 Aufgabenpaare, 362 Fundstellen, 6 Verknüpfungen abgeglichen")
    else:
        print(text, end="")
