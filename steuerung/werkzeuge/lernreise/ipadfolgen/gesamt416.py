"""Abgleich zweier Durchgänge derselben früheren App und Zuordnung zum aktuellen Plan."""
from collections import Counter
import json

from plan import NEUE_TONPROBEN, HEFTSTART, TONPROBEN, expected_rows, inventory, verteilen, verlange
from spaetlauf import lesen


def prüfe():
    stand = "4161ac078e8d48740abca98a7b012b8f2775fc8a"
    lang, a = lesen("ipad-durchlauf-4161ac0.json", stand,
                    "52200864841/job/161422083761", (65, 13, 1))
    kurz, b = lesen("ipad-einzelproben-4161ac0.json", stand,
                    "52200864841/job/161422083893", (39, 10, 7))
    später, c = lesen("ipad-durchlauf-f2d4718.json",
                      "f2d47184e20b65d4bf76f980473c3e50ec9b4475",
                      "52210096100/job/161451752520", (34, 7, 1))
    verlange(lang["zeitgrenzeMinuten"] == 305 and len(kurz["zeitgrenzen"]) == 5, "Zeitgrenzen")
    verlange(all(type(z.get("zeile")) is int and z["zeile"] > 0 for z in lang["einträge"]
                 if z["ergebnis"] == "failed"), "Herkunft der Fehlermeldungen")
    plan = verteilen(inventory())
    ui = {r["id"]: i for i, teil in enumerate(plan, 1) for r in expected_rows(teil["ui"])}
    nativ = [r["name"] for teil in plan for r in expected_rows(teil["swiftdata"])
             if r["id"] not in HEFTSTART + TONPROBEN + NEUE_TONPROBEN]
    extra = ["betriebsprobeReiseheft", "betriebsprobeLesetippUndMusik"]
    verlange(len(plan) == 12 and len(ui) == 265 and set(a) | set(b) | set(c) <= set(ui), "UI")
    verlange(len(lang["nativ"]) == 44 and Counter(lang["nativ"] + extra)
             == Counter(später["nativ"]) == Counter(nativ), "Native Gruppen")
    gemeinsam = set(a) & set(b)
    kreuz = Counter((a[k], b[k]) for k in gemeinsam)
    verlange(kreuz == {("passed", "passed"): 31, ("failed", "failed"): 9,
                       ("passed", "unterbrochen"): 2, ("failed", "unterbrochen"): 3},
             "Paarvergleich unter gleicher Produktkennung")
    alle_drei = {i for i in gemeinsam & set(c) if a[i] == b[i] == c[i] == "failed"}
    verlange(alle_drei == {"ChnobelUITests.LernmaterialUITests.test" + e for e in
                          ("BildspracheWechseltZwischenLuzernUndBern",
                           "FragefadenZeigtBelegUndWechseltDieDarstellung",
                           "HausKurzaufgabeBleibtFluechtigUndUnbekannteWoerterOffen")},
             "Wiederholte Abweichungen")
    for k, wert in sorted(a.items()):
        if wert != "passed":
            print("LANGPROBE-416 " + json.dumps({"id": k, "teil": ui[k], "durchlauf": wert,
                  "einzel": b.get(k), "anderesProdukt": c.get(k)}, sort_keys=True))
    print("LANGPROBE-V1", len(a), len(b), len(gemeinsam), len(alle_drei), len(lang["nativ"]))


if __name__ == "__main__":
    prüfe()
