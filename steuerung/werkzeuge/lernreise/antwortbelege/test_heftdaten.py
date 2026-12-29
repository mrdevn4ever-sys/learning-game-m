"""Regressionsproben für den Soll-Datenleser. Die Originaldateien bleiben unverändert."""

import re
import unittest
from pathlib import Path
from unittest.mock import patch

import heftdaten


_WURZEL = next(p for p in Path(__file__).resolve().parents if (p / "docs" / "lehrplan").is_dir())
_ORDNER = _WURZEL / "docs" / "lehrplan"


class HeftdatenTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.daten = heftdaten.lesen(_WURZEL)

    def test_vollständiges_register(self):
        schlüssel = [(d["kanton"], d["code"]) for d in self.daten]
        self.assertEqual(schlüssel, sorted(set(schlüssel)))
        self.assertEqual(len(schlüssel), 2562)
        self.assertEqual(len({d["heft"] for d in self.daten}), 60)
        self.assertEqual(len({(d["heft"], d["nummer"]) for d in self.daten}), 1405)
        for d in self.daten:
            self.assertEqual(set(d), set("kanton code klasse frage antworten richtig impuls schritt grund heft nummer".split()))
            self.assertEqual(len(d["antworten"]), 2)
            self.assertIn(d["richtig"], (0, 1))
            self.assertNotIn("<br>", str(d))
            if d["code"].startswith("FS"):
                self.assertIn(d["code"][:4], {"LU": ("FS1E", "FS2F"), "BE": ("FS1F", "FS2E")}[d["kanton"]])

    def test_antwortreihenfolge_erklärung_und_umbruch(self):
        d = next(d for d in self.daten if d["code"] == "MA.1.A.1.a")
        self.assertEqual((d["heft"], d["nummer"], d["klasse"]), ("docs/lehrplan/mathefragen-1.md", 1, 1))
        self.assertEqual(d["antworten"], ["In der weiten Reihe.", "In der engen Reihe."])
        self.assertEqual(d["richtig"], 1)
        self.assertEqual(d["grund"], "Beim Bilden von vier Paaren bleibt ein Knopf der engen Reihe übrig. Fünf ist mehr als vier.")
        self.assertTrue(any("Fenster\n\nRückgabe" in d["frage"] for d in self.daten))
        self.assertTrue(any("Stuhl.\nIm Regen" in a for d in self.daten for a in d["antworten"]))

    def _verwerfen(self, datei, fälle):
        pfad = _ORDNER / datei
        original = heftdaten._inhalt
        text = original(pfad)
        for muster, ersatz in fälle:
            with self.subTest(datei=datei, muster=muster, ersatz=ersatz):
                änderung = re.sub(muster, ersatz, text, count=1, flags=re.MULTILINE)
                self.assertNotEqual(änderung, text)
                with patch.object(heftdaten, "_inhalt", lambda p: änderung if p == pfad else original(p)):
                    with self.assertRaises(ValueError):
                        heftdaten.lesen(_WURZEL)

    def test_nummern_und_lösungen(self):
        self._verwerfen("mathefragen-1.md", [
            (r"^### 02 ·", "### 01 ·"),
            (r"^\*\*01\*\*  .+\n\n", ""),
            (r"^\*\*02\*\*", "**01**"),
            (r"^## Lösungen zum Vergleichen", "**43**  Mehr.\n\n## Lösungen zum Vergleichen"),
            (r"^\*\*01 · B\*\*", "**01 · A**"),
            (r"^\*\*01 · B\*\*  .+", "**01 · B**  Anderer Wortlaut."),
            (r"^\*\*01\*\*  .+", "**01**  <br>"),
            (r"^Beim Bilden von vier Paaren.+", " "),
            (r"^\| 01 \| MA\.1\.A\.1\.a ", "| 01 | MA.1.A.1.b "),
            (r"#page=12", "#page=13"),
            (r"^\| 01 \| .+\n", ""),
            (r"^\[Chnobel .+", "Keine Quelle"),
        ])

    def test_profile_klassen_und_quellen(self):
        self._verwerfen("sprachfragen-fs1f-3.md", [
            (r"Bern \(deutschsprachig\)", "Luzern"),
            (r"3\. Klasse", "4. Klasse"),
            (r"\[BE 1\]", "[LU 1]"),
            (r"\(https://be\.lehrplan\.ch/[^)]+\)", ""),
        ])
        self._verwerfen("stufen-LU.tsv", [
            (r"^LU\tBG\.1\.A\.1\.a\t", "BE\tBG.1.A.1.a\t"),
            (r"^LU\tBG\.1\.A\.1\.a.*\n", ""),
            (r"^LU\tBG\.1\.A\.1\.a.*", r"\g<0>\n\g<0>"),
            (r"station-BG\.1\.A\.1\.a-v1\t1", "station-BG.1.A.1.a-v1\t2"),
            (r"https://lu\.lehrplan\.ch/[^\t]+", ""),
        ])


if __name__ == "__main__":
    unittest.main()
