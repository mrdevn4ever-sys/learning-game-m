from copy import deepcopy
import unittest

import wissen
from wissensheft import BELEGE, DATEI, KARTEN, bestand, prüfen, quelle, zuordnung


class WissensheftTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.alt = bestand()
        cls.neu = wissen.laden(KARTEN)
        cls.belege = wissen.laden(BELEGE)

    def test_alle_drei_baende_und_einbettung(self):
        daten = prüfen(self.alt, self.neu, self.belege)
        self.assertEqual(DATEI.read_text(), quelle(daten))
        self.assertEqual(sum(len(e["karte"]["begriffe"]) for e in daten), 352)

    def test_jeder_beleg_gehoert_zum_genauen_wortlaut_und_zur_aufgabe(self):
        for e in self.neu:
            k = e["karte"]
            self.assertEqual(self.belege[k["id"]], zuordnung(e))
            for teil in ("karte", "fall"):
                for feld in e[teil]:
                    kopie = deepcopy(e)
                    wert = kopie[teil][feld]
                    kopie[teil][feld] = wert + (["Zusatz"] if type(wert) is list else " Zusatz")
                    with self.subTest(id=k["id"], teil=teil, feld=feld):
                        self.assertNotEqual(self.belege[k["id"]], zuordnung(kopie))

    def test_jede_vertauschte_loesung_wird_zurueckgewiesen(self):
        for i, e in enumerate(self.neu):
            kopie = self.neu.copy()
            kopie[i] = deepcopy(e)
            f = kopie[i]["fall"]
            f["andere"], f["passend"] = f["passend"], f["andere"]
            with self.subTest(id=e["karte"]["id"]), self.assertRaises(ValueError):
                prüfen(self.alt, kopie, self.belege)

    def test_auch_mit_neuem_beleg_kein_fremdverweis_und_keine_doppelwahl(self):
        for i, e in enumerate(self.neu):
            for art in ("verweis", "antwort", "quelle", "gruppe", "suchform"):
                kopie = self.neu.copy()
                kopie[i] = deepcopy(e)
                k, f = kopie[i]["karte"], kopie[i]["fall"]
                if art == "verweis":
                    k["weiter"][1] = self.alt[i]["id"]
                elif art == "antwort":
                    f["andere"] = f["passend"]
                elif art == "quelle":
                    k["url"] = "https://name@beispiel.org/test"
                elif art == "gruppe":
                    kopie[i]["bereich"] = "natur"
                else:
                    k["begriffe"][0] = "Text + Zusatz"
                neu = {**self.belege, k["id"]: zuordnung(kopie[i])}
                with self.subTest(id=k["id"], art=art), self.assertRaises(ValueError):
                    prüfen(self.alt, kopie, neu)

    def test_fehlt_ein_band_oder_eine_quelle(self):
        for alt, neu, belege in ((self.alt[1:], self.neu, self.belege),
                                 (self.alt, self.neu[:-1], self.belege),
                                 (self.alt, self.neu, dict(list(self.belege.items())[1:]))):
            with self.assertRaises(ValueError):
                prüfen(alt, neu, belege)
