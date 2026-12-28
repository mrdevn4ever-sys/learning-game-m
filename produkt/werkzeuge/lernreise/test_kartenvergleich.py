"""Prüft die zwei Belegkarten jeder Aufgabe und die Auslieferung ohne Netz."""

import itertools
import json
from pathlib import Path
import unittest


ROOT = Path(__file__).resolve().parents[2]
INHALT = ROOT / "inhalte" / "lernreise"
SWIFT = ROOT / "Packages" / "Sources" / "TaskEngine"


def lesen(datei):
    return json.loads((INHALT / datei).read_text(encoding="utf-8"))


class KartenvergleichTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.karten = lesen("wissen-v1.json") + lesen("wissen-v2.json")
        cls.karten.extend(e["karte"] for e in lesen("wissen-v3.json"))
        cls.katalog = {k["id"]: k for k in cls.karten}
        cls.aufgaben = lesen("kartenvergleich-v1.json")

    def test_lieferung(self):
        text = (SWIFT / "Vergleichsfragen.swift").read_text(encoding="utf-8")
        self.assertEqual(text.count('"""'), 2)
        self.assertEqual(text.split('"""')[1].strip(),
                         (INHALT / "kartenvergleich-v1.json").read_text(encoding="utf-8").strip())

    def test_alle_nachbarn_beidseitig(self):
        self.assertEqual(len(self.katalog), 120)
        self.assertEqual(len(self.aufgaben), 120)
        erwartet = {(k["id"], ziel) for k in self.karten for ziel in k["weiter"]}
        vorhanden = [(a, b) for f in self.aufgaben
                     for a, b in itertools.permutations((f["eins"], f["zwei"]))]
        self.assertCountEqual(vorhanden, erwartet)
        self.assertEqual(len(erwartet), 240)

    def test_eigenstaendige_fragen(self):
        alt = {k[s] for k in self.karten for s in ("frage", "irrtum", "probiere", "probe", "kurz", "warum")}
        for feld in ("frage", "lösung"):
            neu = {f[feld] for f in self.aufgaben}
            self.assertEqual(len(neu), 120)
            self.assertFalse(neu & alt)

    def test_text_ohne_links_und_versteckte_felder(self):
        for f in self.aufgaben:
            self.assertEqual(set(f), {"eins", "zwei", "frage", "lösung"})
            for feld, ende, grenze in [("frage", "?", 145), ("lösung", ".", 205)]:
                text = f[feld]
                self.assertTrue(text.endswith(ende))
                self.assertEqual(text.strip(), text)
                self.assertGreaterEqual(len(text), 20)
                self.assertLessEqual(len(text), grenze)
                self.assertNotRegex(text, r"@|://|www\.|[\n\r\t<>]")

    def test_zwei_unterschiedliche_belege(self):
        for f in self.aufgaben:
            a, b = (self.katalog[f[feld]] for feld in ("eins", "zwei"))
            for feld in ("url", "beleg", "titel"):
                self.assertNotEqual(a[feld], b[feld])
            for k in (a, b):
                self.assertTrue(k["url"].startswith("https://"))
                self.assertTrue(k["stand"] and k["quelle"] and k["beleg"])


if __name__ == "__main__":
    unittest.main()
