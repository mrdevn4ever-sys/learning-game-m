"""Getrennt gelöste Kontrollfragen. Keine fachliche oder pädagogische Freigabe."""
import hashlib
import json
from pathlib import Path
import sys

ORT = Path(__file__).resolve().parent
sys.path.insert(0, str(ORT.parents[2] / "produkt/werkzeuge/lernreise"))
import zusatzstationen as l

FRAGEN = "39a10e02d6e838354d7c40ed79b0ca7584a604203ff95d04a51e7561983cfe5d"
ANTWORTEN = "d7b616c90ca5ac160a0e8fc998806ac566cfe75c2e4593f3474fcc38ea80cf21"


def vergleichen(daten, datei):
    fragen = [{**{k: t[k] for k in ("code", "impuls", "frage") if k in t},
               "antworten": sorted(t["antworten"], reverse=True)} for t in daten]
    l.prüfe(hashlib.sha256(json.dumps(fragen, ensure_ascii=False).encode()).hexdigest() == FRAGEN,
            "Die Fragen stimmen nicht mehr mit der vorgelegten Fassung überein.")
    l.prüfe(hashlib.sha256(datei).hexdigest() == ANTWORTEN, "Vergleichsdatei verändert")
    antworten = json.loads(datei)
    l.prüfe(len(antworten) == len(daten) == 88 and set(antworten) == {x["code"] for x in daten},
            "Unvollständige Gegenprobe")
    for t in daten:
        l.prüfe(antworten[t["code"]] == t["antworten"][t["richtig"]], t["code"])


if __name__ == "__main__":
    daten = l.daten()
    datei = (ORT / "zusatz-zweitantworten.json").read_bytes()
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
    print("88 Kontrollfragen stimmen überein. Alle 88 einzeln vertauschten Schlüssel erkannt.")
