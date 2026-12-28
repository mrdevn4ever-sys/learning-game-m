"""Positive und negative Gegenproben für die kantonale Fachübersicht."""
import os
import re
from pathlib import Path
import unittest
from unittest.mock import patch
import fachuebersicht as fach


class Fachübersicht(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.root = Path(os.environ.get("CHNOBEL_AUFTRAG") or Path(__file__).resolve().parents[3])
        if "CHNOBEL_BERICHT" in os.environ:
            cls.auftrag = Path(os.environ["CHNOBEL_BERICHT"])
        else:
            ordner = cls.root / "docs/lehrplan"
            tabelle = (ordner / "fachuebersicht.md").read_text(encoding="utf-8")
            version = re.search(r"/commit/([0-9a-f]{40})\)", tabelle)
            if version is None:
                raise ValueError("Kein Produktstand in der Fachübersicht")
            cls.auftrag = ordner / ("auftragsabgleich-" + version[1][:7] + ".json")

    def test_beide_profile_mit_passender_fremdsprache(self):
        daten = fach.tabelle(self.root, self.auftrag)
        self.assertEqual(len(daten), 120)
        index = {(ort, name, stufe): (anzahl, titel) for ort, name, stufe, _, _, _, anzahl, _, _, titel in daten}
        self.assertEqual(len(index), 120)
        self.assertEqual(index["LU", "Englisch", 3][0], 21)
        self.assertEqual(index["BE", "Französisch", 3][0], 20)
        self.assertNotIn(("BE", "Englisch", 3), index)
        self.assertNotIn(("LU", "Französisch", 4), index)
        self.assertIn("Doppelt und zurück", index["LU", "Mathematik", 1][1])
        text = fach.bericht(daten, "a" * 40)
        self.assertEqual(text.count("Themenbezug BNE"), 2)
        self.assertEqual(text.count("#page="), 140)
        self.assertIn("MI.2.1.b · [Blatt 17]", text)
        self.assertIn("[Blatt 9](https://lu.lehrplan.ch/container/LU_DE_Modul_MI.pdf#page=9)", text)

    def verwerfen(self, name, ändern):
        original = fach.lese
        vorher = original(self.root, name)
        nachher = ändern(vorher)
        self.assertNotEqual(vorher, nachher)
        with patch.object(fach, "lese", side_effect=lambda root, n: nachher if n == name else original(root, n)):
            with self.assertRaises(ValueError):
                fach.tabelle(self.root, self.auftrag)

    def test_doppelte_lektion(self):
        self.verwerfen("Lernpfad", lambda t: t.replace('"ma-1-differenz"', '"ma-1-doppelt"'))

    def test_vertauschte_hilfeseite(self):
        self.verwerfen("Modulbeispiele", lambda t: t.replace("|ma-1-doppelt|", "|deutsch-1-reim-v1|"))

    def test_abweichende_fehlerwahl(self):
        self.verwerfen("Modulhinweistext", lambda t: t.replace('"wahl": "3"', '"wahl": "unbekannt"', 1))

    def test_fehlender_hinweis_der_dritten_frage(self):
        self.verwerfen("Modulinhalt", lambda t: re.sub(r'"hinweis1": "[^"]+"', '"hinweis1": ""', t, count=1))

    def test_grundpaar_doppelt(self):
        self.verwerfen("ModulfragenPraxis", lambda t: t.replace("|B|", "|A|", 1))


if __name__ == "__main__":
    unittest.main()
