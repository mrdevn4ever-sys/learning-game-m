"""Prüft Zuordnung, Quellangaben und Grenzen. Keine Beurteilung der Didaktik."""
from collections import Counter
from datetime import date
from hashlib import sha256
from pathlib import Path
from urllib.parse import urlsplit
import json
import unittest

ROOT = Path(__file__).resolve().parents[3]
DATEN = ROOT / "produkt/inhalte/lernreise/karten-v1.json"
MATRIX = ROOT / "docs/lehrplan/lernreise-v1.json"
FACH = {
    "deutsch": ("D", "D"), "englisch": ("FS1E", "FS2E"),
    "franzoesisch": ("FS2F", "FS1F"), "nmg": ("NMG", "NMG"),
    "informatik": ("MI", "MI"), "musik": ("MU", "MU"),
    "gestalten": ("BG", "BG"), "technik": ("TTG", "TTG"),
    "sport": ("BS", "BS"), "bne": (None, None),
}
ORTE = {"LU": "Luzern", "BE": "Bern"}


class Teilbezuege(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.matrix = json.loads(MATRIX.read_bytes())
        cls.karten = json.loads(DATEN.read_bytes())["karten"]
        cls.zeilen = cls.matrix["karten"]

    def test_kartenstand(self):
        self.assertEqual(sha256(DATEN.read_bytes()).hexdigest(), self.matrix["kartenSha256"])
        self.assertFalse(self.matrix["vollständig"])
        self.assertFalse(self.matrix["fachlicheFreigabe"])
        self.assertEqual(len(self.karten), 168)
        self.assertEqual(len({k["id"] for k in self.zeilen}), 168)
        self.assertEqual([k["id"] for k in self.karten], [z["id"] for z in self.zeilen])
        for k in self.karten:
            self.assertEqual(k["freigabe"], "offen")
            self.assertEqual(k["lehrplanbezug"], "offen")

    def test_quellen_je_fach_und_kanton(self):
        quellen = self.matrix["quellen"]
        self.assertEqual(Counter((q["fach"], q["kanton"]) for q in quellen),
                         Counter((fach, ort) for fach in FACH for ort in ORTE))
        for q in quellen:
            url = urlsplit(q["url"])
            self.assertEqual(url.scheme, "https")
            self.assertEqual(url.netloc, q["kanton"].lower() + ".lehrplan.ch")
            self.assertLessEqual(date.fromisoformat(q["ausgabe"]), date.fromisoformat(q["abruf"]))
            self.assertEqual(q["abruf"], self.matrix["stand"])

    def test_sprachen_und_teilbezuege(self):
        for i, (ort, name) in enumerate(ORTE.items()):
            zahlen = Counter()
            for k, z in zip(self.karten, self.zeilen, strict=True):
                self.assertTrue(z["bezug"].strip() and z["grenze"].strip())
                fach = k["fach"]
                code = z[ort]
                if not k["angeboten"][name]:
                    self.assertIsNone(code)
                    self.assertIn(fach, ("englisch", "franzoesisch"))
                    zahlen["fehlt"] += 1
                elif fach == "bne":
                    self.assertIsNone(code)
                    zahlen["bne"] += 1
                elif code is None:
                    zahlen["offen"] += 1
                else:
                    self.assertEqual(code.split(".")[0], FACH[fach][i])
                    zahlen["teilbezug"] += 1
            self.assertEqual(zahlen, {"teilbezug": 119, "fehlt": 6, "bne": 18, "offen": 25})


if __name__ == "__main__":
    unittest.main()
