"""Fragen zu Auftrag und Grundlage vor der eigenen Korrektur."""
import argparse
import json

from lernziele import ROOT, eindeutig, fordere

BASIS = ROOT / "produkt/inhalte/lernreise"
QUELLE = BASIS / "klaerungen-v1.json"
ZWEIT = ROOT / "steuerung/werkzeuge/lernreise/klaerantworten-v1.json"
DATEI = ROOT / "produkt/Packages/Sources/TaskEngine/Klaerinhalt.swift"


def laden(pfad):
    return json.loads(pfad.read_bytes(), object_pairs_hook=eindeutig)


def text(s, minimum, maximum):
    return isinstance(s, str) and minimum <= len(s) <= maximum and s == s.strip() and s.isprintable() and not any(
        z in s for z in ('"""', "://", "ß", "@", "|", "\\", ":", ";"))


def prüfen(daten, gegen, bezug):
    fordere(isinstance(daten, list) and len(daten) == 147 and len(bezug) == 147, "147 Kurzaufgaben erwartet")
    fordere(isinstance(gegen, list) and len(gegen) == 294, "294 Antworten erwartet")
    bekannt = {k["frage"] for k in bezug}
    ziele = set()
    gründe = set()
    for i, (z, k) in enumerate(zip(daten, bezug, strict=True)):
        ziel = k["abschnitt"]
        fordere(isinstance(z, dict) and set(z) == {"ziel", "fragen"} and z["ziel"] == ziel and ziel not in ziele,
                ziel + " Zuordnung")
        ziele.add(ziel)
        fordere(isinstance(z["fragen"], list) and len(z["fragen"]) == 2, ziel + " Paar")
        for j, a in enumerate(z["fragen"]):
            fordere(isinstance(a, list) and len(a) == 4, ziel + " Felder")
            frage, richtig, anders, grund = a
            fordere(text(frage, 15, 160) and frage.endswith("?") and frage not in bekannt,
                    ziel + " Frage")
            fordere(text(richtig, 1, 62) and text(anders, 1, 62)
                    and richtig.casefold() != anders.casefold(), ziel + " Optionen")
            fordere(text(grund, 15, 170) and grund not in gründe, ziel + " Erklärung")
            bekannt.add(frage)
            gründe.add(grund)
            b = gegen[2 * i + j]
            fordere(isinstance(b, dict) and set(b) == {"frage", "optionen", "wahl"}
                    and frage == b["frage"] and b["optionen"] in ([richtig, anders], [anders, richtig])
                    and b["wahl"] == richtig, ziel + " Zweitantwort")
    return daten


def quelle(daten):
    inhalt = json.dumps(daten, ensure_ascii=False, indent=1, sort_keys=True)
    return ('// Erzeugt mit produkt/werkzeuge/lernreise/klaerungen.py --schreiben\n'
            'extension Klärung {\n    static let inhalt = #"""\n' + inhalt + '\n"""#\n}\n')


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--schreiben", action="store_true")
    args = parser.parse_args()
    daten = prüfen(laden(QUELLE), laden(ZWEIT), laden(BASIS / "freifragen-v1.json"))
    swift = quelle(daten)
    if args.schreiben:
        DATEI.write_bytes(swift.encode())
    fordere(DATEI.read_bytes() == swift.encode(), "Rückfragen im Paket abweichend")
    print("294 Rückfragen mit verdeckter Zweitwahl zu 147 Kurzaufgaben geprüft.")
