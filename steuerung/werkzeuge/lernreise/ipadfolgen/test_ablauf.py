import json
from pathlib import Path
import unittest

from ablauf import Beobachtung, KLASSE, WEGE

FILTER = "testTageszielEigeneAntwortUndFreiwilligeWiederholung"
BILD = "testWeiterBildwahlNurImPassendenKantonNachNeustart"


def grenze(name, status, klasse=KLASSE):
    return f"Test Case '-[{klasse} {name}]' {status}."


class AblaufTests(unittest.TestCase):
    def setUp(self):
        self.x = Beobachtung()
        self.x.lesen(grenze(FILTER, "started"))
        self.x.lesen('    t =    13.29s Tap "tag-wiederholen" Switch')

    def test_suche_nach_taste(self):
        for i in range(12):
            self.x.lesen(f"t = {14+i}.00s Press Target Application x, then drag to y")
        self.x.lesen('t = 26.03s Checking existence of \x60"tag-leer" Any\x60')
        self.x.lesen('t = 26.305s Find the "tag-leer" Any')
        self.assertEqual(self.x.lesen(grenze(FILTER, "failed")),
                         dict(methode=FILTER, taste="tag-wiederholen", letzteSuche="tag-leer",
                              suchvorgänge=2, wischversuche=12, abstandMS=13015))
        self.assertIsNone(self.x.bericht())

    def test_kein_ergebnis_fuer_erfolg_oder_auslassen(self):
        for status in ("passed", "skipped"):
            self.setUp()
            self.assertIsNone(self.x.lesen(grenze(FILTER, status)))
            self.assertIsNone(self.x.bericht())

    def test_abbruch_wird_keinem_anderen_fall_zugerechnet(self):
        self.assertIsNone(self.x.lesen(grenze(BILD, "started")))
        self.assertIsNone(self.x.bericht())
        self.x.lesen('t = 0.2s Tap "bildweg-hilfe" Button')
        self.assertIsNone(self.x.lesen(grenze(FILTER, "failed")))

    def test_keine_eingabewerte_oder_fremden_kennungen(self):
        for s in ('Type "Privat"', 'Find the "Privat" TextField', 'Tap "Privat" Button',
                  'Checking existence of "bildweg-hinweis" Any', 'Find the "tag-leer-Privat" Any'):
            self.x.lesen("t = 15.00s " + s)
        self.assertIsNone(self.x.bericht())
        self.x.lesen('t = 18s Find the "tag-leer" Any mit Privat')
        text = json.dumps(self.x.lesen(grenze(FILTER, "failed")))
        self.assertNotIn("Privat", text)
        self.assertNotIn("bildweg", text)
        self.assertIn("tag-leer", text)

    def test_zeiten_werden_nicht_ueber_neustart_vermischt(self):
        self.x.lesen('t = 0s Find the "tag-leer" Any')
        z = self.x.bericht()
        self.assertIsNone(z["taste"])
        self.assertIsNone(z["abstandMS"])
        self.assertEqual(z["letzteSuche"], "tag-leer")

    def test_fremde_suite_oder_unbekannter_fall(self):
        for n, k in ((FILTER, "ChnobelUITests.AndereTests"), ("testFremd", KLASSE)):
            self.x.lesen(grenze(n, "started", k))
            self.x.lesen('t = 1s Tap "tag-wiederholen" Button')
            self.assertIsNone(self.x.lesen(grenze(n, "failed", k)))

    def test_alle_acht_methoden_und_kennungen(self):
        p = Path("produkt/App")
        tests = (p / "ChnobelUITests/LernmaterialUITests.swift").read_text(encoding="utf-8")
        ansichten = [f.read_text(encoding="utf-8") for f in (p / "Chnobel/Views").glob("*.swift")]
        self.assertEqual(len(WEGE), 8)
        for name, werte in WEGE.items():
            start = "func " + name + "()"
            self.assertEqual(tests.count(start), 1)
            rumpf = tests.split(start)[1].split("\n    }")[0]
            for wert in werte.split():
                self.assertIn('"' + wert + '"', rumpf, name)
                if wert == "bildweg-wahl-1":
                    muster = r'.accessibilityIdentifier("bildweg-wahl-\(i)")'
                elif wert in ("bruch-blatt-aufgabe", "bruch-blatt-schritt"):
                    muster = '.accessibilityIdentifier(aufgabe ? "bruch-blatt-aufgabe" : "bruch-blatt-schritt")'
                else:
                    muster = '.accessibilityIdentifier("' + wert + '")'
                self.assertEqual(sum(x.count(muster) for x in ansichten), 1, wert)
