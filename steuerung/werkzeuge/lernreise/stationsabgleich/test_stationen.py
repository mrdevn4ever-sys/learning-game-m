"""Gezielte Fehler in Kopien der echten Register und Stationsinhalte."""
import sys
import unittest
from pathlib import Path

import stationen

APP = Path(__file__).resolve().parents[4]


class Stationsvergleich(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.daten = stationen.daten(APP)
        cls.liste = stationen.register(APP, "LU")
        cls.code = cls.liste[0]["Stufencode"]

    def fehler(self, erwartet, zeile=None, station=None):
        register = [self.liste[0] | (zeile or {})] + self.liste[1:]
        daten = self.daten | {self.code: self.daten[self.code] | (station or {})}
        with self.assertRaisesRegex(ValueError, erwartet):
            stationen.prüfe("LU", register, daten)

    def test_ausgangsdaten(self):
        z = stationen.vergleich(APP)
        self.assertEqual([z["LU"]["zeilen"], z["BE"]["zeilen"], z["gemeinsam"],
                          z["stationen"]], [1281, 1281, 1157, 1405])

    def test_doppelte_und_fehlende_zeile(self):
        with self.assertRaisesRegex(ValueError, "Zuordnung"):
            stationen.prüfe("LU", self.liste + self.liste[:1], self.daten)
        with self.assertRaisesRegex(ValueError, "Umfang"):
            stationen.prüfe("LU", self.liste[1:], self.daten)

    def test_fremdes_profil_und_fremde_quelle(self):
        self.fehler("Zuordnung", {"Kanton": "BE"})
        self.fehler("Fundstelle", {"Quelle": "https://be.lehrplan.ch/"})
        self.fehler("Fundstelle", {"PDF-Blatt": "0"})

    def test_stationsverweis_und_titel(self):
        self.fehler("Verweis", {"Station": self.liste[1]["Station"]})
        self.fehler("Titel", {"Stationstitel": "Ein anderer Auftrag"})

    def test_klasse_und_zyklus(self):
        kl = self.daten[self.code]["klasse"]
        self.fehler("Klasse", {"Stationsklasse": str(kl % 6 + 1)})
        self.fehler("Zyklus", {"Zyklen": "2" if kl <= 2 else "1"})

    def test_feld_fehlt(self):
        for name in stationen.FELDER:
            with self.subTest(name=name):
                self.fehler(name, station={name: "   "})

    def test_wiederholter_auftrag(self):
        self.fehler("Wechsel", station={"wechsel": self.daten[self.code]["auftrag"]})

    def test_antworten_und_index(self):
        for optionen in [["A"], ["A", " A "], ["A", " "]]:
            self.fehler("Antwortmöglichkeiten", station={"antworten": optionen})
        for index in [-1, len(self.daten[self.code]["antworten"]), True]:
            self.fehler("Lösungsindex", station={"richtig": index})


if __name__ == "__main__":
    if len(sys.argv) > 1 and not sys.argv[1].startswith("-"):
        APP = Path(sys.argv.pop(1))
    unittest.main(verbosity=2)
