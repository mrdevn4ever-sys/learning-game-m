"""Zusätzliche Prüfungen zur Nachverfolgung der beiden Zeitüberschreitungen."""
import unittest

from nachpruefen import lesen, zuordnen
from plan import inventory, verteilen


class Nachpruefung(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.folgen = verteilen(inventory())

    def setUp(self):
        self.daten = lesen()

    def pruefen(self):
        return zuordnen(self.folgen, self.daten)

    def test_tatsaechliche_zuordnung(self):
        gruppen = self.pruefen()
        self.assertEqual([len(z["fehler"]) for z in gruppen], [4, 4, 3, 5, 4, 4, 4, 4, 5])
        self.assertEqual([len(z["unterbrochen"]) for z in gruppen], [1, 2, 0, 0, 0, 0, 0, 0, 2])

    def test_verlorener_fall(self):
        self.daten["zuordnung"]["alle"].pop()
        self.assertRaises(ValueError, self.pruefen)

    def test_falsche_gruppe(self):
        self.daten["zuordnung"]["alle"][0]["folge"] = 10
        self.assertRaises(ValueError, self.pruefen)

    def test_abbruch_als_erfolg(self):
        self.daten["läufe"][1]["ergebnis"] = "success"
        self.assertRaises(ValueError, self.pruefen)

    def test_abweichende_fehlerliste(self):
        self.daten["zuordnung"]["gruppen"][3]["fehler"].pop()
        self.assertRaises(ValueError, self.pruefen)

    def test_doppelt_gemeldet(self):
        zeilen = self.daten["läufe"][0]["einträge"]
        zeilen[0]["name"] = zeilen[1]["name"]
        self.assertRaises(ValueError, self.pruefen)

    def test_offen_und_beendet_im_selben_lauf(self):
        lauf = self.daten["läufe"][0]
        lauf["ohneAbschluss"] = [lauf["einträge"][0]["name"]]
        self.assertRaises(ValueError, self.pruefen)
