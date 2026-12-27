"""Prüft die Familienübungen gegen die eingebetteten Übungswege."""
import argparse
import json
import unicodedata

import zielwege
from lernziele import eindeutig, fordere

QUELLE = zielwege.STOFF / "daheim-v1.json"
DATEI = zielwege.ENGINE / "Familienuebungen.swift"


def laden():
    return json.loads(QUELLE.read_text(), object_pairs_hook=eindeutig)


def prüfen(daten):
    ziele = zielwege.prüfen(zielwege.laden())
    fordere(isinstance(daten, list) and len(daten) == len(ziele), "Umfang")
    benutzt = set(zielwege.sammle()[1])
    benutzt.update(zielwege.normal(f[0]) for z in ziele for f in z["fragen"])
    for übung, ziel in zip(daten, ziele):
        ort = ziel["id"]
        fordere(isinstance(übung, dict) and set(übung) == {"id", "idee", "beobachten"}
                and übung["id"] == ort, "Familienübung " + ort)
        for feld, kurz, lang in (("idee", 35, 240), ("beobachten", 18, 170)):
            s = übung[feld]
            fordere(isinstance(s, str) and kurz <= len(s) <= lang and s == " ".join(s.split())
                    and not any(c in s for c in ('ß', ':', ';', '"""#', '\\#'))
                    and all(not unicodedata.category(c).startswith("C") for c in s)
                    and s.endswith(("?", ".", "!") if feld == "idee" else ("?",))
                    and zielwege.normal(s) not in benutzt, feld + " " + ort)
            benutzt.add(zielwege.normal(s))
    return daten


def quelle(daten):
    body = json.dumps(daten, sort_keys=True, ensure_ascii=False, indent=1)
    return ('// Erzeugt mit produkt/werkzeuge/lernreise/daheim.py --schreiben\n'
            'extension Familienübung {\n    static let inhalt = #"""\n' + body + '\n"""#\n}\n')


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--schreiben", action="store_true")
    args = parser.parse_args()
    swift = quelle(prüfen(laden()))
    if args.schreiben:
        DATEI.write_text(swift)
    fordere(DATEI.read_text() == swift, "Abweichende Familienübungen")
    print("147 Familienübungen mit je einer Beobachtungsfrage zugeordnet.")
