"""Spät eingetroffenes Protokoll von 6afaa79 mit drei Durchläufen abgleichen."""
from collections import Counter
import json

from plan import expected_rows, inventory, verteilen, verlange
from spaetlauf import lesen


def prüfe():
    quelle, a = lesen("ipad-durchlauf-6afaa79.json",
                      "6afaa7992bddf2a1ba127afcf8098e4b3486f2f5",
                      "52198705652/job/161415243235", (65, 14, 1))
    vergleich = "4161ac078e8d48740abca98a7b012b8f2775fc8a"
    lang, b = lesen("ipad-durchlauf-4161ac0.json", vergleich,
                    "52200864841/job/161422083761", (65, 13, 1))
    _, c = lesen("ipad-einzelproben-4161ac0.json", vergleich,
                 "52200864841/job/161422083893", (39, 10, 7))
    _, d = lesen("ipad-durchlauf-f2d4718.json",
                 "f2d47184e20b65d4bf76f980473c3e50ec9b4475",
                 "52210096100/job/161451752520", (34, 7, 1))
    verlange(quelle["zeitgrenzeMinuten"] == 305 and len(set(quelle["nativ"])) == 44 and
             Counter(quelle["nativ"]) == Counter(lang["nativ"]), "Native Kennungen")
    verlange(all(type(z.get("zeile")) is int and z["zeile"] > 0
                 for z in quelle["einträge"] if z["ergebnis"] == "failed"), "Fehlerzeilen")
    gemeinsam = set(a) & set(b)
    paar = Counter((a[k], b[k]) for k in gemeinsam)
    verlange(paar == {("passed", "passed"): 60, ("failed", "failed"): 11,
                      ("failed", "passed"): 3, ("passed", "failed"): 1,
                      ("passed", "unterbrochen"): 1}, "Zwei lange Läufe")
    vier = {i for i in gemeinsam if a[i] == b[i] == c.get(i) == d.get(i) == "failed"}
    verlange(vier == {"ChnobelUITests.LernmaterialUITests.test" + e for e in
                      ("FragefadenZeigtBelegUndWechseltDieDarstellung",
                       "HausKurzaufgabeBleibtFluechtigUndUnbekannteWoerterOffen")}, "Vier Läufe")
    plan = verteilen(inventory())
    gruppe = {r["id"]: i for i, teil in enumerate(plan, 1) for r in expected_rows(teil["ui"])}
    verlange(len(gruppe) == 266 and len(plan) == 12 and set(a) <= set(gruppe), "Fehlende Testkennung")
    for name, wert in sorted(a.items()):
        if wert != "passed":
            print("FRUEHLAUF-6AF " + json.dumps({"id": name, "teil": gruppe[name], "alt": wert,
                  "lang": b.get(name), "einzeln": c.get(name), "später": d.get(name)}, sort_keys=True))
    print("FRUEHLAUF-V1", len(a), len(gemeinsam), paar["failed", "failed"], len(vier), len(quelle["nativ"]))


if __name__ == "__main__":
    prüfe()
