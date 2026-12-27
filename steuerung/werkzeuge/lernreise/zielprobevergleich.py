"""Offene getrennte Antworten auf die 441 Zusatzfragen. Kein Freigabeurteil."""
from pathlib import Path
import hashlib
import json
import sys

ORT = Path(__file__).resolve().parent
sys.path.insert(0, str(ORT.parents[2] / "produkt/werkzeuge/lernreise"))
import zielproben as p
from lernziele import fordere, eindeutig

FRAGEN = "79c5116c6ed3fc0dee0e5efcccfe614ed4105822d14902564b0d58ec0542a036"
ANTWORTEN = "d453e4cd0212f0338d4ebaf87bce05a790605748c21265bed2be8e7b4b325579"


def vorlage(daten):
    return {z["id"] + "#" + str(i): [f[0], *sorted(f[1:3], reverse=True)]
            for g in daten for z in g for i, f in enumerate(z["fragen"], 1)}


def vergleich(daten, inhalt):
    fragen = vorlage(daten)
    fordere(hashlib.sha256(json.dumps(fragen, ensure_ascii=False).encode()).hexdigest() == FRAGEN,
            "Die vorgelegten Fragen haben sich verändert")
    fordere(hashlib.sha256(inhalt).hexdigest() == ANTWORTEN, "Gegenantworten verändert")
    gegen = json.loads(inhalt, object_pairs_hook=eindeutig)
    fordere(len(gegen) == 441 and set(gegen) == set(fragen), "Frage fehlt")
    for gruppe in daten:
        for z in gruppe:
            for i, f in enumerate(z["fragen"], 1):
                code = z["id"] + "#" + str(i)
                fordere(f[1] == gegen[code], code)


if __name__ == "__main__":
    daten = p.prüfen(p.laden())
    antworten = (ORT / "zielprobe-zweitantworten.json").read_bytes()
    vergleich(daten, antworten)
    anzahl = 0
    for gruppe in daten:
        for z in gruppe:
            for i, f in enumerate(z["fragen"], 1):
                f[1], f[2] = f[2], f[1]
                try:
                    vergleich(daten, antworten)
                except ValueError as e:
                    if str(e) != z["id"] + "#" + str(i):
                        raise
                    anzahl += 1
                else:
                    raise ValueError("Nicht erkannte Antwortvertauschung")
                finally:
                    f[1], f[2] = f[2], f[1]
    fordere(anzahl == 441, "Zu wenige Veränderungen")
    print("441 getrennte Zweitantworten stimmen überein. Alle 441 einzelnen Schlüsselvertauschungen erkannt.")
