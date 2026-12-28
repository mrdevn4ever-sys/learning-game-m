"""Abgleich einer getrennten Produktquelle mit der lesbaren Deutschtabelle."""
import argparse
import csv
import json
from pathlib import Path
import re


HIER = Path(__file__).resolve().parent
ZIEL = HIER.parents[2] / "docs/lehrplan/deutschpaare.tsv"
KOPF = ["Code", "Klasse", "Station", "Ziel der Vertiefung", "Rückfrage", "Aussagegrenze",
        "LU Zyklus", "LU Blatt", "BE Zyklus", "BE Blatt im Teildruck", "BE Teildruck"]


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
    paare = einlesen([daten / f"deutschpaar-{name}-v1.json" for name in ("verstehen", "ausdruck", "sprache")], "code")
    alt = einlesen([daten / f"{name}-v1.json" for name in
                   ("deutsch-sprechen", "deutsch-schreiben", "deutsch-verstehen", "parallel-deutsch", "zusatz-sprache")], "code")
    fordern(len(paare) == 148 and set(paare) == {c for c in alt if c.startswith("D.")}, "Stationsliste inkonsistent")
    with (HIER / "marken/sichtung.tsv").open(encoding="utf-8", newline="") as f:
        marken = [z for z in csv.DictReader(f, delimiter="\t") if z["Code"].startswith("D.")]
    register = {}
    for m in marken:
        for buchstabe in sorted(set(m["Zyklus1"] + m["Zyklus2"])):
            key = (m["Kanton"], m["Code"] + "." + buchstabe)
            fordern(key not in register, key)
            zyklen = [str(i) for i in (1, 2) if buchstabe in m[f"Zyklus{i}"]]
            if m["Kanton"] == "LU":
                register[key] = [",".join(zyklen), m["Blatt"]]
            else:
                quellen = m["Gegenquelle"].split()
                fordern(quellen and m["Gegenblatt"] and all(url.startswith("https://be.lehrplan.ch/")
                        for url in quellen), key)
                register[key] = [",".join(zyklen), m["Gegenblatt"], m["Gegenquelle"]]
    fordern(len(register) == 296, "Andere Anzahl Stufen")
    ergebnis = [KOPF]
    for c in sorted(paare):
        s, b = alt[c], paare[c]
        zeile = [c, str(s["klasse"]), s["titel"], b["ziel"], b["rueckfrage"], b["grenze"]]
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
        print("148 Deutschpaare, 296 Fundstellen mit Berner Teildrucken abgeglichen")
    else:
        print(text, end="")
