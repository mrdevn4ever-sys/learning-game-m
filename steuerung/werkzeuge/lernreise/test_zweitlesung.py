"""Gegenlesung am gebundenen Material. Keine unabhängige Beurteilung."""
import json
from pathlib import Path
import unittest

from produkt.werkzeuge.lernreise.test_schreibprobe import norm


HIER = Path(__file__).resolve().parent
ROOT = HIER.parents[2]


class ZweiteLesung(unittest.TestCase):
    def test_antworten_ohne_formathinweis(self):
        probe = json.loads((HIER / "schreibprobe-antworten-v2.json").read_text(encoding="utf-8"))
        self.assertIs(probe["unabhängigeFreigabe"], False)
        self.assertEqual(probe["quelle"], "produkt/inhalte/lernreise/schreibprobe-v1.json")
        material = json.loads((ROOT / probe["quelle"]).read_text(encoding="utf-8"))
        self.assertEqual(len(material), 147)
        form, offen, treffer = [], [], 0
        for i, (z, antwort) in enumerate(zip(material, probe["antworten"], strict=True), 1):
            wert = norm(antwort, z["art"])
            if wert is None:
                form.append((i, antwort, z["art"]))
            elif wert not in {norm(a, z["art"]) for a in z["loesungen"]}:
                offen.append(i)
            else:
                treffer += 1
        self.assertEqual(form, [(51, "11 Uhr", "zahl")])
        self.assertEqual(offen, [])
        self.assertEqual(treffer, 146)
        self.assertIn("11", material[50]["loesungen"])
        self.assertTrue({"Birne", "Birnen"}.issubset(material[41]["loesungen"]))
        self.assertIn("Rohrlänge", material[55]["loesungen"])


if __name__ == "__main__":
    unittest.main()
