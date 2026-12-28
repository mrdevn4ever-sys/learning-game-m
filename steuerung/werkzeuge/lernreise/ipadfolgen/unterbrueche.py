"""Zusätzliche Zuordnung des iPad-Laufs b707f60. Kein Ersatz für den Gerätetest."""
from collections import Counter
from copy import deepcopy
import hashlib
import json
import math

from einzelproben import nachlauf
from nachpruefen import lesen
from plan import BERICHTE, verlange


def ergebnis():
    daten = (BERICHTE / "ipad-einzelproben-b707f60.json").read_bytes()
    objekt = b"blob %d\0" % len(daten) + daten
    verlange(hashlib.sha1(objekt, usedforsecurity=False).hexdigest() ==
             "93e71b5602b1525987f337f3a2d2156613d53956", "Anderer Beleg")
    return json.loads(daten)


def vergleichen(lauf, vorher, register):
    plan = {z["id"]: z["folge"] for z in register if z["art"] == "ui"}
    verlange(len(plan) == 203 and lauf["stand"] == "b707f60b3d07a1fc13a9bc9f26a931985995ac08"
             and lauf["lauf"].endswith("/52204190914/job/161432762179"), "Andere Quelle")
    ende, offen = lauf["einträge"], lauf["ohneAbschluss"]
    verlange(len(ende) == 55 and len(offen) == 11 and lauf["gestartet"] == 66 and
             Counter(z["ergebnis"] for z in ende) == Counter(passed=47, failed=8),
             "Andere Anzahl")
    verlange(all(type(z["sekunden"]) in (int, float) and math.isfinite(z["sekunden"])
                 and z["sekunden"] > 0 for z in ende), "Dauer fehlt")
    def identität(name):
        return "ChnobelUITests." + name.replace("/", ".")
    namen = {identität(z["name"]) for z in ende} | {identität(name) for name in offen}
    verlange(len(namen) == 66 and namen <= plan.keys(), "Falsche oder doppelte Methode")
    fehler = {name for g in vorher for name in g["fehler"]}
    abbruch = {name for g in vorher for name in g["unterbrochen"]}
    fehler.update(identität(z["name"]) for z in ende if z["ergebnis"] == "failed")
    abbruch.update(identität(name) for name in offen)
    verlange(len(fehler) == 39 and len(abbruch) == 15, "Andere Gruppierung")
    return [dict(folge=i, fehler=sorted(n for n in fehler if plan[n] == i),
                 unterbrochen=sorted(n for n in abbruch if plan[n] == i)) for i in range(1, 10)]


if __name__ == "__main__":
    alt = nachlauf()
    plan = lesen()["zuordnung"]["alle"]
    quelle = ergebnis()
    gruppen = vergleichen(quelle, alt, plan)
    for feld in ("doppelt", "fremd", "dauer", "ergebnis"):
        probe = deepcopy(quelle)
        if feld == "doppelt":
            probe["ohneAbschluss"][0] = probe["einträge"][0]["name"]
        elif feld == "fremd":
            probe["ohneAbschluss"][0] = "Probe/niemalsGestartet"
        elif feld == "dauer":
            probe["einträge"][0]["sekunden"] = 0
        else:
            probe["einträge"][0]["ergebnis"] = "unbekannt"
        try:
            vergleichen(probe, alt, plan)
        except ValueError:
            continue
        raise ValueError("Unentdeckte Änderung " + feld)
    print("UNTERBRUECHE-V1", json.dumps(gruppen, sort_keys=True))
