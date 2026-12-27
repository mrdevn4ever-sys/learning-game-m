"""Redaktionelle Lernwege aus den drei versionierten Fragebanken einbetten."""
import argparse
from pathlib import Path
import json
import re
from lernziele import ROOT, eindeutig, fordere

ENGINE = ROOT / "produkt/Packages/Sources/TaskEngine"
STOFF = ROOT / "produkt/inhalte/lernreise"
DATEI = ENGINE / "Zielinhalt.swift"
BEREICHE = {"SpracheZahl": 48, "Welt": 43, "Praxis": 56}


def normal(text):
    return " ".join(text.casefold().strip().split()).rstrip(" .!?")


def sammle():
    quellen = {}
    tests = set()
    for fach, n in BEREICHE.items():
        pfad = ENGINE / f"Modulfragen{fach}.swift"
        zeilen = [z.split("|") for z in pfad.read_text().splitlines() if re.search(r"\|[AB]\|", z)]
        ids = [z[0] for z in zeilen if z[1] == "A"]
        fordere(len(ids) == len(set(ids)) == n and len(zeilen) == 2*n, "Abschnitte " + fach)
        tests.update(normal(z[2]) for z in zeilen)
        quellen[fach] = ids
    return quellen, tests


def laden():
    return {fach: json.loads((STOFF / f"ziel{fach.lower()}-v1.json").read_text(), object_pairs_hook=eindeutig)
            for fach in BEREICHE}


def prüfen(daten):
    quellen, tests = sammle()
    fordere(set(daten) == set(BEREICHE), "Bereiche")
    fragen = set()
    ergebnis = []
    for fach, ids in quellen.items():
        bereich = daten[fach]
        fordere(isinstance(bereich, list) and len(bereich) == len(ids), "Umfang " + fach)
        bestand = {z["id"]: z for z in bereich}
        fordere(set(bestand) == set(ids), "Ziele " + fach + " " + str(set(ids).symmetric_difference(bestand.keys())))
        for kennung in ids:
            z = bestand[kennung]
            fordere(set(z) == {"id", "vorwissen", "darstellung", "fragen"}, "Schema " + kennung)
            def text(s):
                return isinstance(s, str) and 1 <= len(s) <= 600 and s == s.strip() and not any(
                    k in s for k in ["ß", "\n", "\r", "\t", '"""#', "\\#", "  "])
            fordere(text(z["vorwissen"]) and text(z["darstellung"]) and z["vorwissen"] != z["darstellung"],
                    "Vorwissen oder Darstellung " + kennung)
            fordere(isinstance(z["fragen"], list) and len(z["fragen"]) == 4, "Vier Fälle " + kennung)
            for nummer, f in enumerate(z["fragen"]):
                ort = f"{kennung} Frage {nummer + 1}"
                fordere(isinstance(f, list) and len(f) == 6 and all(text(n) for n in f), "Felder " + ort)
                auftrag, richtig, anders, tipp, schritt, grund = f
                fordere(normal(auftrag) not in tests | fragen, "Doppelte Frage " + ort + " " + auftrag)
                fragen.add(normal(auftrag))
                fordere(richtig != anders and len(richtig) <= 220 and len(anders) <= 220, "Wahl " + ort)
                fordere(len({normal(n) for n in (tipp, schritt, grund)}) == 3 and
                        all(n != richtig for n in (tipp, schritt)), "Hilfe " + ort)
            ergebnis.append(z)
    fordere(len(ergebnis) == 147 and len(fragen) == 588, "Katalogumfang")
    return ergebnis


def quelle(zeilen):
    body = json.dumps(zeilen, sort_keys=True, ensure_ascii=False, indent=1)
    return ('// Erzeugt mit produkt/werkzeuge/lernreise/zielwege.py --schreiben\n'
            'extension Zielweg {\n    static let inhalt = #"""\n' + body + '\n"""#\n}\n')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--schreiben", action="store_true")
    args = parser.parse_args()
    swift = quelle(prüfen(laden()))
    if args.schreiben:
        DATEI.write_text(swift)
    fordere(DATEI.read_text() == swift, "Quellstand Zielinhalt.swift")
    print("147 Abschnitte mit 588 eigenen Aufgaben und getrennten Modulfragen konsistent.")


if __name__ == "__main__":
    main()
