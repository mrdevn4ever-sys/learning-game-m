"""Offene Struktur- und Zuordnungsprüfung. Keine fachliche Abnahme."""
import json
import sys
import textwrap
from collections import Counter
from pathlib import Path


def eindeutig(paare):
    if len(dict(paare)) != len(paare):
        raise ValueError("Doppelte Kennung")
    return dict(paare)


def prüfen(katalog, inhalte):
    if set(inhalte) != set(katalog) or len(inhalte) != 108:
        raise ValueError("Andere Auswahl")
    for kennung, eintrag in inhalte.items():
        if type(eintrag) is not list or len(eintrag) != 5 or len(set(eintrag)) != 5:
            raise ValueError(kennung)
        for feld, grenze in zip(eintrag, (210, 100, 100, 130, 240), strict=True):
            if not isinstance(feld, str) or not 5 <= len(feld) <= grenze or feld != feld.strip():
                raise ValueError(kennung)
        if not eintrag[0].endswith("?") or eintrag[0] in katalog[kennung]:
            raise ValueError(kennung)
    if any(len({r[i] for r in inhalte.values()}) != 108 for i in range(5)):
        raise ValueError("Doppelte Texte")


def haupt(root):
    ordner = root / "produkt/inhalte/lernreise"
    katalog = {}
    klassen = Counter()
    for name in ["forschen", "forscher-umwelt", "forscher-alltag", "forscher-miteinander"]:
        block = json.loads((ordner / (name + "-v1.json")).read_text("utf-8"), object_pairs_hook=eindeutig)
        zeilen = block["familien"] if name == "forschen" else block
        if len(zeilen) != (36 if name == "forschen" else 24):
            raise ValueError(name)
        for f in zeilen:
            if f["id"] in katalog:
                raise ValueError("Doppelter Ausgangsfall")
            katalog[f["id"]] = [f["frage"], f["folgefrage"]]
            klassen[f["klasse"]] += 1
    if klassen != Counter({k: 18 for k in range(1, 7)}):
        raise ValueError("Stufe")
    swift = (root / "produkt/Packages/Sources/TaskEngine/Forscherfall.swift").read_text("utf-8")
    _, teil = swift.split('let text = #"""')
    roh, _ = teil.split('"""#')
    daten = json.loads(textwrap.dedent(roh), object_pairs_hook=eindeutig)
    prüfen(katalog, daten)
    abgewiesen = 0
    for name, r in daten.items():
        for fehler in [r[:-1], [r[0], r[1], r[1], *r[3:]], [katalog[name][1], *r[1:]],
                       r[:3] + ["", r[4]], r[:4] + ["A" * 241], ["Ohne Fragezeichen", *r[1:]]]:
            try:
                prüfen(katalog, {**daten, name: fehler})
            except ValueError:
                abgewiesen += 1
            else:
                raise ValueError("Gegenprobe übersehen")
    print("FORSCHERBELEGE-V1", len(daten), *[klassen[k] for k in range(1, 7)], abgewiesen)


if __name__ == "__main__":
    haupt(Path(sys.argv[1]))
