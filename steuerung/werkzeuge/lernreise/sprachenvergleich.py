"""Getrennt gelöste Kontrollfragen. Keine fachliche oder pädagogische Freigabe."""
import hashlib
import json
from pathlib import Path
import sys

ORT = Path(__file__).resolve().parent
sys.path.insert(0, str(ORT.parents[2] / "produkt/werkzeuge/lernreise"))
import sprachstationen as l

FRAGEN = "4f98c2cd08b8b16a08b77ff02ddcbe80141c4edd907c20aebad636fbec1ebb1f"
ANTWORTEN = "f0ba5907597d610d8754ce41a08a871c97f7c371a74292f0e2838691e021d3c2"


def vergleichen(daten, datei):
    fragen = [{"code": t["code"], "frage": t["frage"],
               "antworten": sorted(t["antworten"], reverse=True)} for t in daten]
    l.prüfe(hashlib.sha256(json.dumps(fragen, ensure_ascii=False).encode()).hexdigest() == FRAGEN,
            "Die Fragen stimmen nicht mehr mit der vorgelegten Fassung überein.")
    l.prüfe(hashlib.sha256(datei).hexdigest() == ANTWORTEN, "Vergleichsdatei verändert")
    antworten = json.loads(datei)
    l.prüfe(len(antworten) == len(daten) == 201 and set(antworten) == {x["code"] for x in daten},
            "Unvollständige Gegenprobe")
    for t in daten:
        l.prüfe(antworten[t["code"]] == t["antworten"][t["richtig"]], t["code"])


if __name__ == "__main__":
    daten = l.daten()
    datei = (ORT / "sprachen-zweitantworten.json").read_bytes()
    vergleichen(daten, datei)
    for i, t in enumerate(daten):
        probe = daten.copy()
        probe[i] = dict(t, richtig=1 - t["richtig"])
        try:
            vergleichen(probe, datei)
        except ValueError as e:
            if str(e) != t["code"]:
                raise
        else:
            raise ValueError("Unbemerkte Vertauschung in " + t["code"])
    print("201 Kontrollfragen stimmen überein. Alle 201 einzeln vertauschten Schlüssel erkannt.")
