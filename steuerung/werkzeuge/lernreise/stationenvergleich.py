"""Getrennt gelöste Kontrollfragen. Keine fachliche oder pädagogische Freigabe."""
import hashlib
import json
from pathlib import Path
import sys

ORT = Path(__file__).resolve().parent
sys.path.insert(0, str(ORT.parents[2] / "produkt/werkzeuge/lernreise"))
import lernstationen as l

FRAGEN = "4458bc17dc285650318a15fc6d7312721c9229479768effcc834244c95f97767"
ANTWORTEN = "39c78724f89a348ddb33880f65633fe2f9c4b06b738a9fc71ab6132ee8ec5676"


def vergleichen(daten, datei):
    fragen = [{"code": t["code"], "frage": t["frage"],
               "antworten": sorted(t["antworten"], reverse=True)} for t in daten]
    l.prüfe(hashlib.sha256(json.dumps(fragen, ensure_ascii=False).encode()).hexdigest() == FRAGEN,
            "Die Fragen stimmen nicht mehr mit der vorgelegten Fassung überein.")
    l.prüfe(hashlib.sha256(datei).hexdigest() == ANTWORTEN, "Vergleichsdatei verändert")
    antworten = json.loads(datei)
    l.prüfe(len(antworten) == len(daten) == 144 and set(antworten) == {x["code"] for x in daten},
            "Unvollständige Gegenprobe")
    for t in daten:
        l.prüfe(antworten[t["code"]] == t["antworten"][t["richtig"]], t["code"])


if __name__ == "__main__":
    daten = l.prüfen([l.laden(p) for p in l.QUELLEN], l.laden(l.STUFEN)["eintraege"])
    datei = (ORT / "stationen-zweitantworten.json").read_bytes()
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
    print("144 Kontrollfragen stimmen überein. Alle 144 einzeln vertauschten Schlüssel erkannt.")
