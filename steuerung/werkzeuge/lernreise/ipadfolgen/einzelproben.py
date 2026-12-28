"""Ergänze verspätete iPad-Ergebnisse, ohne die neun Gruppen zu verändern."""
from collections import Counter
import hashlib
import json
import math

from nachpruefen import lesen, zuordnen
from plan import BERICHTE, inventory, verlange, verteilen


def zusatz():
    daten = (BERICHTE / "ipad-einzelproben-87b835d.json").read_bytes()
    verlange(hashlib.sha256(daten).hexdigest() ==
             "2cba815a89ccd74962c818be8ff2bdb6dd4aeffe434fca60dce1db3e9acbefc3", "Geänderte Einzelproben")
    return json.loads(daten)


def abgleichen(gruppen, plan, lauf):
    namen = {z["id"]: z["folge"] for z in plan if z["art"] == "ui"}
    verlange(len(namen) == 203 and lauf["produkt"] == "87b835d82e2a41db968d14310e1a9f4bc40e1eb4"
             and lauf["lauf"].endswith("/52188723508/job/161383125472")
             and lauf["ergebnis"] == "failure", "Falsche Quelle")
    einträge = lauf["einträge"]
    verlange(len(einträge) == len({z["id"] for z in einträge}) == lauf["gestartet"] == 39 and
             Counter(z["ergebnis"] for z in einträge) == Counter(passed=28, failed=9, unterbrochen=2)
             and (lauf["bestanden"], lauf["fehler"], lauf["unterbrochen"]) == (28, 9, 2)
             and len(lauf["zeitgrenzen"]) == 2, "Fehlende Einzelproben")
    fehler = {n for g in gruppen for n in g["fehler"]}
    offen = {n for g in gruppen for n in g["unterbrochen"]}
    neu = []
    for z in einträge:
        n, nr, art = z["id"], z["folge"], z["ergebnis"]
        verlange(n in namen and nr == namen[n], "Andere Gruppe")
        sek = z.get("sekunden")
        if art == "unterbrochen":
            verlange("sekunden" not in z, "Dauer ohne Testende")
        else:
            verlange(type(sek) in (int, float) and math.isfinite(sek) and 0 < sek <= 22 * 60,
                     "Fehlende Dauer")
        if art == "passed":
            continue
        ziel = fehler if art == "failed" else offen
        if n not in ziel:
            neu.append([nr, n, art])
        ziel.add(n)
    verlange(neu == lauf["zusätzlich"] and len(fehler) == 39 and len(offen) == 7,
             "Andere Nachprüfung")
    return [{"folge": i, "fehler": sorted(n for n in fehler if namen[n] == i),
             "unterbrochen": sorted(n for n in offen if namen[n] == i)} for i in range(1, 10)]


def nachlauf():
    daten = lesen()
    alt = zuordnen(verteilen(inventory()), daten)
    return abgleichen(alt, daten["zuordnung"]["alle"], zusatz())


if __name__ == "__main__":
    for gruppe in nachlauf():
        print("EINZELPROBEN-V1", json.dumps(gruppe, sort_keys=True))
