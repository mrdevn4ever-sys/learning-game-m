import unittest
from copy import deepcopy

import antwortspuren as spur


class AntwortspurenTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.daten = spur.laden(spur.QUELLE)

    def abweisen(self, feld, wert, id_="deutsch-1-laute-zusatz"):
        z = deepcopy(self.daten)
        next(e for e in z if e["abschnitt"] == id_)[feld] = wert
        with self.assertRaises(ValueError):
            spur.prüfen(z)

    def test_vollstaendig_und_identisch(self):
        self.assertEqual(spur.erzeugen(self.daten).encode("utf-8"), spur.ZIEL.read_bytes())
        self.assertEqual(73, sum(bool(v["stelle"]) for v in self.daten))

    def test_alle_auftragsbindungen(self):
        for z in self.daten:
            with self.subTest(ziel=z["abschnitt"]):
                self.abweisen("frage", z["frage"] + "?", z["abschnitt"])

    def test_falsche_fundstelle(self):
        self.abweisen("stelle", "ein anderer Laut")

    def test_keine_loesung_im_hinweis(self):
        self.abweisen("impuls", "Starte doch mit F.")
        self.abweisen("stelle", "rot", "technik-2-faden-v1")

    def test_kein_konflikt_mit_befunden(self):
        self.abweisen("weitere", ["i!"])
        self.abweisen("weitere", ["f"])
        self.abweisen("weitere", ["Wort", "WORT"])
        self.abweisen("erneut", {"i": "Noch einmal."}, "deutsch-1-laute-zusatz")
        self.abweisen("erneut", {"gruener": ""}, "englisch-3-farbe-v1")

    def test_keine_varianten_bei_genauer_schreibweise_oder_zahl(self):
        self.abweisen("weitere", ["101"], "informatik-4-pixel-v2")
        self.abweisen("weitere", ["2"], "mathematik-1-paare-zusatz")

    def test_keine_fremden_inhalte_oder_schluessel(self):
        self.abweisen("impuls", "https://example.org/")
        self.abweisen("variante", {"b": "Schau noch einmal hin."})
        self.abweisen("eingabe", "Wert")

    def test_keine_fehlenden_doppelten_oder_vertauschten_eintraege(self):
        with self.assertRaises(ValueError):
            spur.eindeutig([("a", 1), ("a", 2)])
        for liste in (self.daten[:-1], [self.daten[1]] + self.daten[1:], self.daten[::-1]):
            with self.assertRaises(ValueError):
                spur.prüfen(liste)
