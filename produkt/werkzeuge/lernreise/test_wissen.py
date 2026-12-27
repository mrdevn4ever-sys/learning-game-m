from copy import deepcopy
import unittest

from wissen import BELEGE, DATEI, QUELLE, laden, prüfen, quelle


class WissenTest(unittest.TestCase):
    def setUp(self):
        self.karten = laden(QUELLE)
        self.belege = laden(BELEGE)

    def test_version(self):
        self.assertEqual(DATEI.read_text(), quelle(prüfen(self.karten, self.belege)))

    def test_andere_quelle_oder_aussage(self):
        for feld in ["quelle", "url", "kurz", "richtig", "beleg", "stand"]:
            with self.subTest(feld=feld), self.assertRaises(ValueError):
                daten = deepcopy(self.karten)
                daten[0][feld], daten[4][feld] = daten[4][feld], daten[0][feld]
                if feld == "stand":
                    daten[0][feld] = "27.12.2027"
                prüfen(daten, self.belege)

    def test_zwei_unterschiedliche_nachbarn(self):
        k = self.karten[0]
        for ids in [[k["id"], k["weiter"][0]], k["weiter"][:1] * 2,
                    ["nicht-vorhanden", k["weiter"][0]], [k["weiter"][0], self.karten[5]["id"]]]:
            with self.subTest(ids=ids), self.assertRaises(ValueError):
                daten = deepcopy(self.karten)
                daten[0]["weiter"] = ids
                prüfen(daten, self.belege)

    def test_keine_zusaetzlichen_daten(self):
        self.karten[0]["eingabe"] = "Beispiel"
        with self.assertRaises(ValueError):
            prüfen(self.karten, self.belege)
