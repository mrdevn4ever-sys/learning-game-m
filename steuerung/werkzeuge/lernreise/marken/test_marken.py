"""Fehlende Kennungen, vertauschte Stufen und falsche Hinweise müssen auffallen."""
from copy import deepcopy
import hashlib
from pathlib import Path
import unittest

from pruefen import RASTER, auswertung, lade


class MarkenTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.daten = lade(Path(__file__).resolve().parents[4])

    def test_protokoll_und_pfeile(self):
        self.assertEqual(hashlib.sha256(RASTER.read_bytes()).hexdigest(),
                         "80ff7936f47472bcd799fcc18b12ed0686b68f82ee022cb1ec6972d9ecff6cda")
        sicht = self.daten[0]
        self.assertEqual(sum(z["Orientierung"] == ">" for z in sicht), 6)
        self.assertEqual(sum(bool(z["Gegenquelle"]) for z in sicht), 36)
        self.assertEqual(sum(z["Code"].startswith("BS.6.") and z["Kanton"] == "BE" for z in sicht), 4)

    def test_beide_profile(self):
        erg = auswertung(*self.daten)
        self.assertEqual(erg["LU"]["klassen"], [237, 222, 198, 197, 226, 201])
        self.assertEqual(erg["BE"]["klassen"], [237, 222, 197, 198, 226, 201])
        self.assertEqual(set(erg), {"LU", "BE"})

    def test_fehlender_und_doppelter_strang(self):
        sicht, *rest = self.daten
        with self.assertRaisesRegex(ValueError, "Aufbauten"):
            auswertung(sicht[:-1], *rest)
        with self.assertRaisesRegex(ValueError, "Doppelt"):
            auswertung([*sicht[:-1], sicht[0]], *rest)

    def test_abweichungen(self):
        for code, feld, wert, fehler in [
            ("MA.1.A.3", "Zyklus2", "defg", "Zyklus 2"),
            ("MA.1.A.3", "Grund2", "e", "Grund2"),
            ("MA.1.B.3", "Grund2", "d", "Grund2"),
            ("MA.2.C.3", "Orientierung", "d", "Orientierung"),
            ("MI.2.3", "Orientierung", "-", "Pfeil"),
            ("MI.2.1", "Blatt", "17", "Blatt"),
            ("BS.1.C.1/2", "Zyklus1", "a", "Zyklus 1"),
            ("TTG.2.C.1/2", "Quelle", "https://be.lehrplan.ch/", "Quelle"),
            ("FS1E.2.A.1", "Ausgabe", "2022-08-01", "Ausgabe"),
        ]:
            with self.subTest(code=code, feld=feld):
                sicht, *rest = self.daten
                zeilen = [dict(z) for z in sicht]
                zeile = next(z for z in zeilen if z["Kanton"] == "LU" and z["Code"] == code)
                zeile[feld] = wert
                with self.assertRaisesRegex(ValueError, fehler):
                    auswertung(zeilen, *rest)

    def test_abweichung_in_der_app(self):
        a, b, swift, t = self.daten
        app = deepcopy(swift)
        app["BE"]["zeilen"][0]["ausgabe"] = "2016-02-29"
        with self.assertRaisesRegex(ValueError, "Swift"):
            auswertung(a, b, app, t)

    def test_abweichung_in_der_stationsliste(self):
        for code, feld, wert, fehler in [
            ("FS2E.2.A.1.a", "Stationsklasse", "4", "Sprachbeginn"),
            ("MI.2.2.b", "Stationsklasse", "3", "Informatik"),
            ("MA.1.A.3.e", "Stationsklasse", "5", "Zeitpunkt"),
            ("MA.1.A.3.c", "Zyklen", "2", "Tabelle"),
            ("D.3.C.1.b", "Station", "", "Station"),
            ("D.3.C.1.b", "Quelle", "https://lu.lehrplan.ch/", "Tabelle"),
        ]:
            with self.subTest(code=code, feld=feld):
                a, b, swift, t = self.daten
                listen = deepcopy(t)
                row = next(z for z in listen["BE"] if z["Stufencode"] == code)
                row[feld] = wert
                with self.assertRaisesRegex(ValueError, fehler):
                    auswertung(a, b, swift, listen)

    def test_berner_teilquellen(self):
        sicht, *rest = self.daten
        d = [z for z in sicht if z["Kanton"] == "BE" and z["Code"].startswith("D.")]
        self.assertEqual(len(d), 28)
        self.assertEqual(sum(len(z["Gegenquelle"].split()) for z in d), 29)
        self.assertTrue(all(z["Gegenquelle"] for z in d))
        zeilen = [dict(z) for z in sicht]
        next(z for z in zeilen if z["Kanton"] == "BE" and z["Code"] == "D.3.C.1")["Gegenquelle"] = "https://lu.lehrplan.ch/"
        with self.assertRaisesRegex(ValueError, "Gegenquelle"):
            auswertung(zeilen, *rest)


if __name__ == "__main__":
    unittest.main()
