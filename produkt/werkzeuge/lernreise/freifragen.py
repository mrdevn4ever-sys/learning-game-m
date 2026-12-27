"""Abgleich aller Kurzaufgaben mit den Lernabschnitten und verdeckt gelösten Aufgaben."""
import argparse
from collections import Counter
import json
import re
from unicodedata import normalize

from lernziele import ROOT, eindeutig, fordere

ORDNER = ROOT / "produkt/Packages/Sources/TaskEngine"
DATEI = ORDNER / "Freitextinhalt.swift"
QUELLE = ROOT / "produkt/inhalte/lernreise/freifragen-v1.json"
ZWEIT = ROOT / "steuerung/werkzeuge/lernreise/freiantworten-v1.json"
TEXTE = "hinweis tipp beispiel grund zeigen vergleich".split()
FELDER = set("abschnitt basis art frage format passend abweichend".split() + TEXTE)


def laden(pfad):
    return json.loads(pfad.read_bytes(), object_pairs_hook=eindeutig)


def norm(s, art):
    s = normalize("NFC", s.strip())
    if art == "zahl":
        fordere(re.fullmatch("[0-9]{1,4}", s), "Nur ganze Zahlen von 0 bis 9999")
        return str(int(s))
    if art == "genau":
        return s
    s = s[:-1] if s and s[-1] in ".!?" else s
    return " ".join(s.split()).lower().replace("’", "'")


def klar(s, maximum):
    return isinstance(s, str) and 1 <= len(s) <= maximum and s.strip() == s and s.isprintable() and not any(
        x in s for x in ('"""', "://", "@", "ß", "|", "\\", ";"))


def prüfen(daten, blind):
    for liste in (daten, blind):
        fordere(isinstance(liste, list) and len(liste) == 147 and
                all(isinstance(z, dict) for z in liste), "147 Einträge erwartet")
    for feld in ["abschnitt", "frage"] + TEXTE:
        fordere(len({z.get(feld) for z in daten if isinstance(z.get(feld), str)}) == 147, feld)
    ids = {r.split("|")[0] for r in (ORDNER / "Modulbeispiele.swift").read_text().splitlines()
           if r.startswith("modul-v1-")}
    fordere(len(ids) == 294, "Bezugskatalog")
    fordere(Counter(z.get("art") for z in daten) == {"zahl": 74, "wort": 69, "genau": 4}, "Eingabearten")
    for z, e in zip(daten, blind, strict=True):
        ziel = z["abschnitt"]
        fordere(set(z) == FELDER and z["basis"] in ("A", "B") and
                "modul-v1-" + z["basis"] + "-" + ziel in ids, ziel + " Lernseite")
        fordere(klar(z["frage"], 230) and klar(z["format"], 85)
                and all(klar(z[k], 210) for k in TEXTE)
                and len({z[k] for k in TEXTE}) == len(TEXTE), ziel + " Texte")
        art = z["art"]
        for k in ("passend", "abweichend"):
            fordere(isinstance(z[k], list) and 1 <= len(z[k]) <= 6 and
                    all(klar(w, 65) and not re.search(r"\d{5}", w) for w in z[k]), ziel + " Einträge")
        wörter = z["passend"] + z["abweichend"]
        formen = {norm(w, art) for w in wörter}
        fordere("" not in formen and len(formen) == len(wörter) and
                (art != "zahl" or len(z["passend"]) == 1), ziel + " Schlüssel")
        fordere(set(e) == {"frage", "format", "wahl"} and e["frage"] == z["frage"]
                and e["format"] == z["format"] and klar(e["wahl"], 65) and
                norm(e["wahl"], art) in {norm(w, art) for w in z["passend"]}, ziel + " Zweitantwort")
    return daten


def quelle(daten):
    body = json.dumps(daten, sort_keys=True, ensure_ascii=False, indent=1)
    return ('// Erzeugt mit produkt/werkzeuge/lernreise/freifragen.py --schreiben\n'
            'extension Freifrage {\n    static let inhalt = #"""\n' + body + '\n"""#\n}\n')


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--schreiben", action="store_true")
    args = parser.parse_args()
    swift = quelle(prüfen(laden(QUELLE), laden(ZWEIT)))
    if args.schreiben:
        DATEI.write_text(swift)
    fordere(DATEI.read_text() == swift, "Abweichende Kurzaufgaben")
    print("147 Kurzaufgaben mit verdeckter Gegenprobe, zwei Hilfen, Begründung und zweiter Aufgabe abgeglichen.")
