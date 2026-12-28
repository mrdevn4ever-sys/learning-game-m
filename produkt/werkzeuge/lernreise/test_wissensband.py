from copy import deepcopy
import unittest

import wissen
from wissensband import KARTEN, BELEGE, DATEI, prüfen, quelle, zuordnung


class WissensbandTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.alt = wissen.laden(wissen.QUELLE)
        cls.daten = wissen.laden(KARTEN)
        cls.belege = wissen.laden(BELEGE)

    def test_beide_baende(self):
        self.assertEqual(wissen.DATEI.read_text(), wissen.quelle(wissen.prüfen(self.alt, wissen.laden(wissen.BELEGE))))
        self.assertEqual(DATEI.read_text(), quelle(prüfen(self.alt, self.daten, self.belege)))

    def test_jede_karte_gegen_alle_felder(self):
        for i, k in enumerate(self.daten):
            for feld in k:
                fall = deepcopy(k)
                fall[feld] = "29.12.2026" if feld == "stand" else self.daten[(i + 4) % 36][feld]
                self.assertNotEqual(k[feld], fall[feld])
                kopie = self.daten.copy()
                kopie[i] = fall
                with self.subTest(karte=k["id"], feld=feld), self.assertRaises(ValueError):
                    prüfen(self.alt, kopie, self.belege)

    def test_verweis_ohne_gegenrichtung_auch_mit_neuem_beleg(self):
        for i, k in enumerate(self.daten):
            for j in range(2):
                kopie = self.daten.copy()
                kopie[i] = deepcopy(k)
                kopie[i]["weiter"][j] = self.daten[(i + 4) % 36]["id"]
                belege = self.belege.copy()
                belege[k["id"]] = zuordnung(kopie[i])
                with self.subTest(karte=k["id"], j=j), self.assertRaises(ValueError):
                    prüfen(self.alt, kopie, belege)

    def test_fremder_beleg_in_jeder_position(self):
        for i, k in enumerate(self.daten):
            for feld in ["stand", "quelle", "url", "sha256"]:
                kopie = deepcopy(self.belege)
                kopie[k["id"]][feld] = "29.12.2026" if feld == "stand" else self.belege[self.daten[(i + 4) % 36]["id"]][feld]
                if kopie == self.belege:
                    kopie[k["id"]][feld] += " falsch"
                with self.subTest(karte=k["id"], feld=feld), self.assertRaises(ValueError):
                    prüfen(self.alt, self.daten, kopie)

    def test_keine_bildschirmadresse_im_kindertext(self):
        for feld, wert in [("kurz", "https://example.com"), ("probe", "www.example.org"),
                           ("url", "http://example.org/seite"), ("url", "https://example.org/a?b=1"),
                           ("url", "https://example.org/b#abschnitt"), ("url", self.alt[0]["url"]),
                           ("frage", "Keine Frage"), ("beleg", "")]:
            kopie = deepcopy(self.daten)
            kopie[3][feld] = wert
            belege = self.belege.copy()
            belege[kopie[3]["id"]] = zuordnung(kopie[3])
            with self.subTest(feld=feld, wert=wert), self.assertRaises(ValueError):
                prüfen(self.alt, kopie, belege)

    def test_keine_gemischte_fassung(self):
        for k in self.daten:
            belege = self.belege.copy()
            del belege[k["id"]]
            with self.assertRaises(ValueError):
                prüfen(self.alt, self.daten, belege)
            daten = self.daten.copy()
            daten.remove(k)
            with self.assertRaises(ValueError):
                prüfen(self.alt, daten, self.belege)

