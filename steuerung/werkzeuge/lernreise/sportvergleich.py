"""Gegenprobe der frei rekonstruierten Reihenfolgen und Kontrollantworten."""
import hashlib
import json
from pathlib import Path
import sys

ORT = Path(__file__).resolve().parent
sys.path.insert(0, str(ORT.parents[2] / "produkt/werkzeuge/lernreise"))
import sportstationen as l

FRAGEN = "915b3dfd4c251ac2a8cb99dd4d750f981f37d99d7955cd33e872903cd316a28c"
ANTWORTEN = "1db562cb0e4a4e4f83a980b897196cf6286dec09f94a8313898d123f418ff97f"


def vergleichen(daten, datei):
    fragen = [{"code": t["code"], "wissen": t["wissen"], "auftrag": t["auftrag"],
               "folge": sorted(t["folge"], reverse=True), "frage": t["frage"],
               "antworten": sorted(t["antworten"], reverse=True)} for t in daten]
    l.prüfe(hashlib.sha256(json.dumps(fragen, ensure_ascii=False).encode()).hexdigest() == FRAGEN,
            "Prüfumfang stimmt nicht mehr mit der gegengelesenen Fassung überein.")
    l.prüfe(hashlib.sha256(datei).hexdigest() == ANTWORTEN, "Geänderte Gegenprobe")
    lösungen = json.loads(datei)
    l.prüfe(len(lösungen) == len(daten) == 150 and set(lösungen) == {x["code"] for x in daten},
            "Unvollständige Ergebnisse")
    for t in daten:
        l.prüfe(lösungen[t["code"]] == t["folge"] + [t["antworten"][t["richtig"]]], t["code"])


if __name__ == "__main__":
    daten = l.daten()
    datei = (ORT / "sport-zweitantworten.json").read_bytes()
    vergleichen(daten, datei)
    for i, t in enumerate(daten):
        a, b, c = t["folge"]
        for falsch in (dict(t, richtig=1-t["richtig"]), dict(t, folge=[b, a, c]), dict(t, folge=[a, c, b])):
            probe = daten.copy()
            probe[i] = falsch
            try:
                vergleichen(probe, datei)
            except ValueError as e:
                if str(e) != t["code"]:
                    raise
            else:
                raise ValueError("Falsche Zuordnung durchgelassen in " + t["code"])
    print("150 Pläne und 150 Kontrollfragen stimmen überein. 450 Vertauschungen erkannt.")
