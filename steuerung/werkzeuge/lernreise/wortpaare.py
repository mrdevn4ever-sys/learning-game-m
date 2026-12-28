"""Vergleiche Stationsquellen, Kontrast und Satz ohne Swift-Leser."""
from collections import Counter
import json
from pathlib import Path
import sys


KURSE = ("FS1E", "FS1F", "FS2E", "FS2F")


def eindeutig(paare):
    if len(dict(paare)) != len(paare):
        raise ValueError("Doppeltes Feld")
    return dict(paare)


def lesen(daten):
    return json.loads(daten, object_pairs_hook=eindeutig)


def prüfe(paare, karten, sätze):
    def verzeichnis(zeilen):
        index = {z["code"]: z for z in zeilen}
        if len(index) != 248 or len(zeilen) != 248:
            raise ValueError("Karten fehlen oder sind doppelt")
        return index

    quelle, kontrast, lücke = map(verzeichnis, (karten, paare, sätze))
    if quelle.keys() != kontrast.keys() or quelle.keys() != lücke.keys():
        raise ValueError("Kartenbestand weicht ab")
    kurse = Counter(code[:4] for code in quelle)
    if kurse != {kurs: 62 for kurs in KURSE}:
        raise ValueError("Verteilung der Kurse")

    def form(text):
        return " ".join(text.casefold().split())

    for code, p in kontrast.items():
        s = quelle[code]
        if set(p) != {"code", "wort", "sinn", "anderes", "bedeutung", "unterschied"}:
            raise ValueError("Feldbestand " + code)
        if any(type(t) is not str or not t.strip() or "\n" in t for t in p.values()):
            raise ValueError("Leeres oder ungültiges Feld " + code)
        if (p["wort"], p["sinn"]) != (s["wort"], s["sinn"]):
            raise ValueError("Stationsbezug " + code)
        if not 20 <= len(p["unterschied"]) <= 200:
            raise ValueError("Länge des Hinweises " + code)
        for a, b in (("wort", "anderes"), ("sinn", "bedeutung")):
            if form(p[a]) == form(p[b]) or not any(c.isalpha() for c in p[b]):
                raise ValueError("Unterscheidbarkeit " + code)
        if ("[" + p["wort"].casefold() + "]") not in lücke[code]["satz"].casefold():
            raise ValueError("Satzbezug " + code)
    return [kurse[k] for k in KURSE]


def main(app):
    wurzel = app / "produkt"
    material = wurzel / "inhalte/lernreise"

    def quelle(name):
        return lesen((material / (name + "-v1.json")).read_text(encoding="utf-8"))

    namen = ["sprache-" + kurs.lower() for kurs in KURSE] + ["zusatz-sprache", "parallel-fremd"]
    karten = [z for name in namen for z in quelle(name) if z["code"].startswith("FS")]
    sätze = quelle("lueckensaetze")
    swift = (wurzel / "Packages/Sources/TaskEngine/Wortunterschiede.swift").read_text(encoding="utf-8")
    _, daten, _ = swift.split('"""')
    paare = lesen(daten)
    kurse = prüfe(paare, karten, sätze)
    a = paare[0]
    fehler = [dict(code=paare[1]["code"]), dict(wort="xxx"), dict(sinn="xxx"),
              dict(anderes=a["wort"].upper()), dict(bedeutung=a["sinn"] + " "),
              dict(unterschied="kurz"), dict(bedeutung="..."), dict(anderes="")]
    for falsch in fehler:
        try:
            prüfe([{**a, **falsch}] + paare[1:], karten, sätze)
        except ValueError:
            continue
        raise RuntimeError("Abweichung übersehen " + str(falsch))
    print("WORTPAARE-V1", len(paare), *kurse, len(fehler))


if __name__ == "__main__":
    main(Path(sys.argv[1]))
