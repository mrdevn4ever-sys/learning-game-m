"""Gegenproben zum Stationsabgleich mit den echten Lehrplantabellen."""

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import wege


WURZEL = Path(__file__).resolve().parents[4]


class Stationsabgleich(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.daten = wege.lesen(WURZEL)

    def gegenprobe(self, name, geändert):
        self.assertNotEqual(geändert, self.daten[name])
        with self.assertRaises(ValueError):
            wege.auswerten({**self.daten, name: geändert})

    def feld(self, name, spalte, wert, index=0):
        zeilen = self.daten[name].copy()
        zeilen[index] = {**zeilen[index], spalte: wert}
        self.gegenprobe(name, zeilen)

    def übersicht(self, fach, klasse, anzahl=None):
        text = self.daten["fachuebersicht"]
        alt = next(z for z in text.splitlines() if z.startswith(f"| {fach} | {klasse} |"))
        felder = alt.split("|")
        felder[6] = f" {anzahl} "
        neu = "|".join(felder) if anzahl is not None else ""
        self.gegenprobe("fachuebersicht", text.replace(alt, neu, 1))

    def test_beide_kantone_mit_120_fachklassen(self):
        self.assertEqual(len(wege.auswerten(self.daten)), 120)

    def test_fremder_kanton_im_register(self):
        self.feld("stufen-LU", "Kanton", "BE")

    def test_erste_klasse_ausserhalb_des_ersten_zyklus(self):
        for name in ("stufen-LU", "stufen-BE"):
            with self.subTest(register=name):
                i = next(i for i, z in enumerate(self.daten[name])
                         if z["Stationsklasse"] == "1" and z["Zyklen"] == "1")
                self.feld(name, "Zyklen", "2", i)

    def test_fehlende_weiterübung(self):
        self.gegenprobe("stationsplus", self.daten["stationsplus"][1:])

    def test_doppelte_weiterübung(self):
        zeilen = self.daten["fallproben"]
        self.gegenprobe("fallproben", [*zeilen, zeilen[0].copy()])

    def test_falscher_titel_oder_falsche_fundstelle(self):
        for name in ("fallproben", "stationsplus"):
            for spalte in ("Titel", "Quelle", "Blatt"):
                with self.subTest(tabelle=name, spalte=spalte):
                    alt = self.daten[name][0][spalte]
                    fremd = next(z[spalte] for z in self.daten[name] if z[spalte] != alt)
                    self.feld(name, spalte, fremd)

    def test_identische_ausgangsfrage_und_übertragung(self):
        self.feld("fallwechsel", "Übertragung", self.daten["fallwechsel"][0]["Ausgangsfrage"])

    def test_fremder_titel_der_übertragung(self):
        self.feld("fallwechsel", "Titel", self.daten["fallwechsel"][1]["Titel"])

    def test_falsche_stationszahl(self):
        self.übersicht("Deutsch", 1, 999)

    def test_fehlende_fachklasse(self):
        self.übersicht("Mathematik", 4)

    def test_bne_ohne_eigene_stationszahl(self):
        self.übersicht("Zusammenleben und Umwelt", 3, 1)


if __name__ == "__main__":
    if len(sys.argv) > 1:
        WURZEL = Path(sys.argv.pop(1))
    unittest.main()
