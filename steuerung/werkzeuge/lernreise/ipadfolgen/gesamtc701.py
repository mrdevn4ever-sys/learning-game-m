"""Früherer Langlauf von c70145f im Vergleich mit vier bereits geprüften Protokollen."""
from collections import Counter
import json

from plan import expected_rows, inventory, verteilen, verlange
from spaetlauf import lesen


def prüfe():
    alt, a = lesen("ipad-durchlauf-c70145f.json",
                   "c70145f59694d1014e2d7177ac1a85cce764c402",
                   "52190474987/job/161388757985", (47, 12, 1))
    lang, b = lesen("ipad-durchlauf-6afaa79.json",
                    "6afaa7992bddf2a1ba127afcf8098e4b3486f2f5",
                    "52198705652/job/161415243235", (65, 14, 1))
    stand = "4161ac078e8d48740abca98a7b012b8f2775fc8a"
    _, c = lesen("ipad-durchlauf-4161ac0.json", stand,
                 "52200864841/job/161422083761", (65, 13, 1))
    _, d = lesen("ipad-einzelproben-4161ac0.json", stand,
                 "52200864841/job/161422083893", (39, 10, 7))
    _, e = lesen("ipad-durchlauf-f2d4718.json",
                 "f2d47184e20b65d4bf76f980473c3e50ec9b4475",
                 "52210096100/job/161451752520", (34, 7, 1))
    verlange(alt["zeitgrenzeMinuten"] == 305 and len(set(alt["nativ"])) == 44 and
             Counter(alt["nativ"]) == Counter(lang["nativ"]), "Native Kennungen")
    verlange(set(a) <= set(b) and Counter((a[k], b[k]) for k in a) == {
        ("passed", "passed"): 46, ("failed", "failed"): 8, ("failed", "passed"): 4,
        ("passed", "failed"): 1, ("unterbrochen", "failed"): 1}, "Gegenüberstellung")
    alle = {i for i in a if a[i] == b[i] == c.get(i) == d.get(i) == e.get(i) == "failed"}
    verlange(alle == {"ChnobelUITests.LernmaterialUITests.test" + ende for ende in
                     ("FragefadenZeigtBelegUndWechseltDieDarstellung",
                      "HausKurzaufgabeBleibtFluechtigUndUnbekannteWoerterOffen")}, "Fünf Auszüge")
    plan = verteilen(inventory())
    ui = {r["id"]: i for i, f in enumerate(plan, 1) for r in expected_rows(f["ui"])}
    verlange(len(ui) == 254 and len(plan) == 11 and set(a) <= set(ui), "Oberfläche")
    for k, wert in sorted(a.items()):
        if wert != "passed":
            print("VORLAUF-C701 " + json.dumps({"id": k, "teil": ui[k], "alt": wert,
                  "vergleich": b[k], "inAllen": k in alle}, sort_keys=True))
    print("VORLAUF-V1", len(a), len(alle), len(alt["nativ"]))


if __name__ == "__main__":
    prüfe()
