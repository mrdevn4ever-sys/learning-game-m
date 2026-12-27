"""Bindet eigene Praxisaufträge an die Stufen beider Kantone und den App-Katalog."""
from pathlib import Path
import argparse
import json

ROOT = Path(__file__).resolve().parents[3]
QUELLE = ROOT / "produkt/inhalte/lernreise/medienlabor-v1.json"
STUFEN = ROOT / "docs/lehrplan/primarstufe/MI.json"
ZIEL = ROOT / "produkt/Packages/Sources/TaskEngine/Medieninhalt.swift"
FELDER = set("code klasse titel ziel wissen auftrag tipp beispiel frage antworten richtig warum wechsel pruefen grenze".split())
CODES = set("""MI.1.1.a MI.1.1.b MI.1.1.c MI.1.2.b MI.1.3.a MI.1.3.c MI.1.4.a MI.1.4.b MI.1.4.c
MI.2.1.c MI.2.1.e MI.2.1.g MI.2.3.a MI.2.3.b MI.2.3.d MI.2.3.e MI.2.3.f MI.2.3.g MI.2.3.h MI.2.3.j MI.2.3.k""".split())


def prüfen(aufträge, stufen):
    def gilt(test, grund):
        if not test:
            raise ValueError(grund)

    gilt(len(aufträge) == 21 and {a["code"] for a in aufträge} == CODES, "Katalog")
    for feld in ("titel", "frage", "auftrag", "wechsel", "grenze"):
        gilt(len({a[feld].strip().casefold() for a in aufträge}) == 21, feld)
    for a in aufträge:
        code = a["code"]
        gilt(set(a) == FELDER, code)
        gilt(type(a["richtig"]) is int and a["richtig"] in (0, 1), code)
        gilt(type(a["antworten"]) is list and len(a["antworten"]) == 2, code)
        texte = [a[f] for f in FELDER - {"klasse", "antworten", "richtig"}] + a["antworten"]
        gilt(all(type(s) is str and s == s.strip() and s and s.isprintable()
                 and not any(c in s for c in ("ß", "://", '"""', ";")) for s in texte), code)
        gilt(len({s.casefold() for s in a["antworten"]}) == 2, code)
        gilt(a["wechsel"] != a["auftrag"] and a["pruefen"] != a["wechsel"], code)
        k = a["klasse"]
        gilt(type(k) is int and 1 <= k <= 6, code)
        gilt(not (code.startswith("MI.2.") and k in (3, 4)), code)
        for ort in ("LU", "BE"):
            basis, buchstabe = code.rsplit(".", 1)
            zeilen = [z for z in stufen if z["kanton"] == ort and z["code"] == basis]
            gilt(len(zeilen) == 1, code)
            z = zeilen[0]
            gilt(buchstabe in z["stufen1" if k < 3 else "stufen2"], code)
            gilt(z["url"] == f"https://{ort.lower()}.lehrplan.ch/container/{ort}_DE_Modul_MI.pdf", code)
            seite = {"MI.1.1": 13, "MI.1.2": 14, "MI.1.3": 15, "MI.1.4": 15,
                     "MI.2.1": 17, "MI.2.3": 19}[basis]
            gilt(seite in z["seiten"], code)


def erzeugen():
    daten = json.loads(QUELLE.read_text(encoding="utf-8"))
    prüfen(daten, json.loads(STUFEN.read_text(encoding="utf-8"))["eintraege"])
    zeilen = [json.dumps(a, ensure_ascii=False, separators=(",", ":")) for a in daten]
    return ('// Erzeugt durch produkt/werkzeuge/lernreise/medienlabor.py\n'
            'extension Medienauftrag {\n    static let inhalt = #"""\n    [\n    '
            + ",\n    ".join(zeilen) + '\n    ]\n    """#\n}\n')


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("--schreiben", action="store_true")
    if p.parse_args().schreiben:
        ZIEL.write_text(erzeugen(), encoding="utf-8")
    if ZIEL.read_bytes() != erzeugen().encode("utf-8"):
        raise SystemExit("App-Katalog weicht ab")
    print("21 Laboraufträge in beiden Kantonsprofilen und im App-Katalog geprüft.")
