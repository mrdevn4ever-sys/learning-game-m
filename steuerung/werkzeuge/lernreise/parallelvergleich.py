"""Getrennt gelöste Kontrollfragen. Keine fachliche oder pädagogische Freigabe."""
import hashlib
import json
from pathlib import Path
import sys

ORT = Path(__file__).resolve().parent
sys.path.insert(0, str(ORT.parents[2] / "produkt/werkzeuge/lernreise"))
import parallelstationen as l

FRAGEN = "23c5c944349a9e4475822ff86e7eea53a641f0804e554b583eec9c664981c6c8"
ANTWORTEN = "91c8c1ec6525ad7b232c277f390f3eb74f19639876d6fb7da1faf9357aed25a2"


def vergleichen(daten, datei):
    fragen = [{**{k: t[k] for k in ("code", "impuls", "frage") if k in t},
               "antworten": sorted(t["antworten"], reverse=True)} for t in daten]
    l.prüfe(hashlib.sha256(json.dumps(fragen, ensure_ascii=False).encode()).hexdigest() == FRAGEN,
            "Die Fragen stimmen nicht mehr mit der vorgelegten Fassung überein.")
    l.prüfe(hashlib.sha256(datei).hexdigest() == ANTWORTEN, "Vergleichsdatei verändert")
    antworten = json.loads(datei)
    l.prüfe(len(antworten) == len(daten) == 199 and set(antworten) == {x["code"] for x in daten},
            "Unvollständige Gegenprobe")
    for t in daten:
        l.prüfe(antworten[t["code"]] == t["antworten"][t["richtig"]], t["code"])


if __name__ == "__main__":
    daten = l.daten()
    datei = (ORT / "parallel-zweitantworten.json").read_bytes()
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
    print("199 Kontrollfragen stimmen überein. Alle 199 einzeln vertauschten Schlüssel erkannt.")
