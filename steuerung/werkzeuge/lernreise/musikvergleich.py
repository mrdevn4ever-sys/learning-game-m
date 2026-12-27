"""Getrennt gelöste Kontrollfragen. Keine fachliche oder pädagogische Freigabe."""
import hashlib
import json
from pathlib import Path
import sys

ORT = Path(__file__).resolve().parent
sys.path.insert(0, str(ORT.parents[2] / "produkt/werkzeuge/lernreise"))
import musikstationen as l

FRAGEN = "856d7dcd62c6956459ebfc3a4d99bbc0dc935523b265c97238dc68c77cd6b9c2"
ANTWORTEN = "ca47a65281c5eec2665f9ea4ec0d0071ec0627b99edf40411239c77f7e8ce2b9"


def vergleichen(daten, datei):
    fragen = [{"code": t["code"], "frage": t["frage"],
               "antworten": sorted(t["antworten"], reverse=True)} for t in daten]
    l.prüfe(hashlib.sha256(json.dumps(fragen, ensure_ascii=False).encode()).hexdigest() == FRAGEN,
            "Die Fragen stimmen nicht mehr mit der vorgelegten Fassung überein.")
    l.prüfe(hashlib.sha256(datei).hexdigest() == ANTWORTEN, "Vergleichsdatei verändert")
    antworten = json.loads(datei)
    l.prüfe(len(antworten) == len(daten) == 110 and set(antworten) == {x["code"] for x in daten},
            "Unvollständige Gegenprobe")
    for t in daten:
        l.prüfe(antworten[t["code"]] == t["antworten"][t["richtig"]], t["code"])


if __name__ == "__main__":
    daten = l.daten()
    datei = (ORT / "musik-zweitantworten.json").read_bytes()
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
    print("110 Kontrollfragen stimmen überein. Alle 110 einzeln vertauschten Schlüssel erkannt.")
