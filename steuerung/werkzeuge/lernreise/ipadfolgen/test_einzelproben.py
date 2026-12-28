import unittest

from einzelproben import abgleichen, lesen, zusatz


class Einzelproben(unittest.TestCase):
    def setUp(self):
        self.plan = lesen()["zuordnung"]
        self.lauf = zusatz()

    def prüfen(self):
        return abgleichen(self.plan["gruppen"], self.plan["alle"], self.lauf)

    def test_ziffernblock_und_klangraster(self):
        gruppen = self.prüfen()
        self.assertEqual(sum(len(g["fehler"]) for g in gruppen), 39)
        self.assertEqual(sum(len(g["unterbrochen"]) for g in gruppen), 7)
        self.assertTrue(any("testAllDigitsRemainReachable" in t for t in gruppen[5]["fehler"]))
        self.assertTrue(any("testMusikWiedergabeOder" in t for t in gruppen[8]["fehler"]))

    def test_doppelter_fall(self):
        self.lauf["einträge"][1] = self.lauf["einträge"][0]
        self.assertRaises(ValueError, self.prüfen)

    def test_abbruch_hat_keine_dauer(self):
        self.lauf["einträge"][-1]["sekunden"] = 10
        self.assertRaises(ValueError, self.prüfen)

    def test_andere_gruppe(self):
        self.lauf["einträge"][0]["folge"] = 9
        self.assertRaises(ValueError, self.prüfen)

    def test_keine_erfundene_zeit(self):
        self.lauf["einträge"][0]["sekunden"] = float("nan")
        self.assertRaises(ValueError, self.prüfen)

    def test_kein_fehlender_nachtrag(self):
        self.lauf["zusätzlich"].pop()
        self.assertRaises(ValueError, self.prüfen)
