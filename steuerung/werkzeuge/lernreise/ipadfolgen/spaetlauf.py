"""Späte Apple-Protokolle prüfen und Fällen im aktuellen Plan zuordnen.

Eine identische Testkennung ist kein Befund für eine spätere App-Fassung.
Der eingefrorene Plan und die früheren Laufzeiten bleiben unverändert.
"""
from collections import Counter
import json

from plan import NEUE_TONPROBEN, BERICHTE, TONPROBEN, HEFTSTART, expected_rows, inventory, verteilen, verlange


def lesen(datei, stand, job, mengen):
    d = json.loads((BERICHTE / datei).read_text(encoding="utf-8"))
    verlange(d["produkt"] == stand and d["lauf"] ==
             "https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/" + job
             and d["ergebnis"] == "failure", "Abweichende Herkunft")
    einträge = d["einträge"]
    ergebnisse = {r["id"]: r["ergebnis"] for r in einträge}
    verlange(len(einträge) == len(ergebnisse) == d["gestartet"] == sum(mengen)
             and (d["bestanden"], d["fehler"], d["unterbrochen"]) == mengen
             and Counter(ergebnisse.values()) == Counter(dict(zip(
                 ("passed", "failed", "unterbrochen"), mengen, strict=True))), "Fehlende Fälle")
    for e in einträge:
        zeit = e.get("ms", e.get("sekunden"))
        if e["ergebnis"] == "unterbrochen":
            verlange(zeit is None, "Unvollständige Ausführung mit Schlusszeit")
        else:
            verlange(type(zeit) in (float, int) and 0 < zeit < 305 * 60000, "Fehlende Laufzeit")
        if e["ergebnis"] == "failed":
            verlange(bool(e.get("befund")), "Fehlender Fehlertext")
    return d, ergebnisse


def nachtrag():
    vorher, a = lesen("ipad-einzelproben-4161ac0.json",
                       "4161ac078e8d48740abca98a7b012b8f2775fc8a",
                       "52200864841/job/161422083893", (39, 10, 7))
    alt, b = lesen("ipad-durchlauf-f2d4718.json",
                   "f2d47184e20b65d4bf76f980473c3e50ec9b4475",
                   "52210096100/job/161451752520", (34, 7, 1))
    verlange(alt["zeitgrenzeMinuten"] == 305 and len(vorher["zeitgrenzen"]) == 5, "Zeitgrenzen")
    plan = verteilen(inventory())
    alle = {r["id"]: i for i, f in enumerate(plan, 1) for r in expected_rows(f["ui"])}
    nativ = [r["name"] for f in plan for r in expected_rows(f["swiftdata"])
             if r["id"] not in TONPROBEN + HEFTSTART + NEUE_TONPROBEN]
    verlange(len(alle) == 265 and len(plan) == 12 and set(a) | set(b) <= set(alle), "UI-Kennungen")
    verlange(len(alt["nativ"]) == 46 and Counter(alt["nativ"]) == Counter(nativ), "Native Kennungen")
    gemeinsam = set(a) & set(b)
    beide = {k for k in gemeinsam if a[k] == b[k] == "failed"}
    verlange(len(gemeinsam) == 11 and beide == {
        "ChnobelUITests.LernmaterialUITests.test" + name for name in
        ("BildspracheWechseltZwischenLuzernUndBern", "FragefadenZeigtBelegUndWechseltDieDarstellung",
         "HausKurzaufgabeBleibtFluechtigUndUnbekannteWoerterOffen")}, "Wiederholte Abweichungen")
    for i in range(1, len(plan) + 1):
        gruppe = {k for k, n in alle.items() if n == i}
        info = {"teil": i, "beideFehler": sorted(beide & gruppe)}
        for kennung, daten in (("4161ac0", a), ("f2d4718", b)):
            info[kennung] = {wert: sorted(k for k in gruppe if daten.get(k) == wert)
                             for wert in ("failed", "unterbrochen")}
        print("NACHLAUF-F2D " + json.dumps(info, sort_keys=True))
    print("NACHLAUF-KONTROLLE 56 42 11 3 46")


if __name__ == "__main__":
    nachtrag()
