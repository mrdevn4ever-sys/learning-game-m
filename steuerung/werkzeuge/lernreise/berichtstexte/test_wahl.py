"""Offene Gegenproben. Der Quellstand ist fest. Keine Testprotokolle im Repository."""
from copy import deepcopy
import json
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import unittest

from testquellen import kopie

import wahl as w


WURZEL = Path(__file__).resolve().parents[4]


class WahltexteTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.stand = w.bindung(w.STAND.read_bytes())
        cls.wurzel = kopie(cls, WURZEL, cls.stand)
        cls.d = w.laden(cls.wurzel, cls.stand)
        cls.bericht = w.lesen(cls.d["jahresbelege-a874b24.json"])
        cls.aufträge = w.lesen(cls.d[cls.bericht["verzeichnis"]])
        cls.inhalt = cls.d["Jahresinhalt.swift"].decode()
        cls.testcode = cls.d["JahresmappeTests.swift"].decode()
        cls.index, cls.zeilen = w.prüfen(cls.wurzel)
        cls.werte = [w.lesen(t) for t in cls.zeilen.splitlines()]

    def abgleich(self, bericht=None, aufträge=None, inhalt=None, testcode=None):
        return w.gruppen(self.bericht if bericht is None else bericht,
                         self.aufträge if aufträge is None else aufträge,
                         self.inhalt if inhalt is None else inhalt,
                         self.testcode if testcode is None else testcode, self.stand)

    def test_auswertungseinheiten_und_grenzen(self):
        self.assertEqual(len(self.abgleich()), 124)
        self.assertEqual(self.index["verläufe"], 992)
        self.assertFalse(self.index["protokollErneutGeprüft"])
        self.assertFalse(self.index["freigabe"])
        self.assertFalse(self.index["unabhängig"])
        self.assertEqual(self.index["wahlurteile"]["entscheidungen"], 11904)
        self.assertEqual(self.index["wahlurteile"]["texte"], [w.JA, w.NEIN])
        for satz in [w.JA, w.NEIN, w.OFFEN, w.GRENZE]:
            gruppe = [r for r in self.werte if r["claim"] == satz]
            geprüft = [r for r in gruppe if r["ergebnis"] == "passed"]
            self.assertEqual(len(geprüft), 124)
            self.assertEqual(sum(r["fallzahlen"]["bestanden"] for r in geprüft), 992)
            for r in geprüft:
                g = r["geltungsbereich"]
                self.assertEqual((g["ausfuehrungsort"], g["population"]), ("adapter", "synthetisch"))
                self.assertEqual(g["kandidat"], self.stand["produkt"])
                self.assertEqual(r["herkunft"]["digestBericht"], self.index["berichtSHA256"])
                self.assertEqual(r["verfahren"], "regeltest")
                self.assertIn("Lernwirkung", g["ausschluesse"])
            offen = [r for r in gruppe if r["ergebnis"] == "open"]
            self.assertEqual(len(offen), 3)
            self.assertEqual({r["geltungsbereich"]["ziel"].split(" · ")[1] for r in offen},
                             {"Sprachausgabe", "Anzeige auf dem iPad", "Darstellung im PDF"})
            for r in offen:
                self.assertEqual(r["verfahren"], "none")
                self.assertNotIn("fallzahlen", r)

    def test_utf8_und_verwechslung_auf_gleicher_zeile(self):
        code = self.d["Jahresmappe.swift"]
        stellen = self.index["stellen"]
        self.assertNotEqual(stellen[w.JA], stellen[w.NEIN])
        for satz, ort in stellen.items():
            treffer = re.fullmatch(r"L(\d+)\.C(\d+)\.UTF8-(\d+)-(\d+)", ort.split("#")[1])
            self.assertIsNotNone(treffer)
            zeile, spalte, start, ende = map(int, treffer.groups())
            self.assertEqual(json.loads(code[start:ende]), satz)
            self.assertTrue(code.splitlines()[zeile-1][spalte-1:].startswith(w.daten(satz)))
        for text in (code.replace(w.daten(w.JA), b'""'), code + w.daten(w.NEIN)):
            with self.assertRaises(ValueError):
                w.quellen(self.stand, {"Jahresmappe.swift": text})

    def test_keine_erweiterung_auf_andere_stufen_oder_kantone(self):
        for feld, wert in [("klasse", 2), ("kanton", "BE"), ("fach", "bne"),
                           ("art", "thematisch"), ("bezug", "MA.1.C.1.a"), ("erwartet", "4 Karten")]:
            b = deepcopy(self.bericht)
            b["gruppen"][0][feld] = wert
            with self.subTest(feld=feld), self.assertRaises(ValueError):
                self.abgleich(bericht=b)
        a = deepcopy(self.aufträge)
        x = next(k for k in a["jahresaufgaben"] if k["BE"] is None)
        x["BE"] = x["LU"]
        with self.assertRaises(KeyError):
            self.abgleich(aufträge=a)

    def test_auslassung_und_unerlaubte_aussage_je_ziel(self):
        for feld, wert in [("ja", 11), ("nein", 11), ("offen", 0), ("unzulässig", 1),
                           ("ausgelassen", 1), ("unzulässig", False), ("ja", 12.0)]:
            b = deepcopy(self.bericht)
            b["gruppen"][-1][feld] = wert
            with self.subTest(feld=feld), self.assertRaises(ValueError):
                self.abgleich(bericht=b)
        b = deepcopy(self.bericht)
        b["messwerte"]["pflicht"] -= 1
        with self.assertRaises(ValueError):
            self.abgleich(bericht=b)

    def test_gleiche_anzahl_mit_verdoppelter_gruppe(self):
        b = deepcopy(self.bericht)
        b["gruppen"][-1] = b["gruppen"][0]
        with self.assertRaises(ValueError):
            self.abgleich(bericht=b)

    def test_sollwert_und_antwortreihenfolge(self):
        with self.assertRaises(ValueError):
            self.abgleich(testcode=self.testcode.replace('"3 Karten"', '"4 Karten"', 1))
        with self.assertRaises(ValueError):
            self.abgleich(inhalt=self.inhalt.replace('"3 Karten"', '"4 Karten"', 1))
        with self.assertRaises(ValueError):
            self.abgleich(inhalt=self.inhalt.replace('"richtig": 0', '"richtig": 1', 1))

    def test_anderer_versuch_oder_hoeheres_urteil(self):
        for feld, wert in [("produkt", "1"*40), ("versuch", 2), ("versuch", True), ("offenSichtbar", False),
                           ("unabhängig", True), ("freigabe", True), ("quelle", "fremd")]:
            with self.subTest(feld=feld), self.assertRaises(ValueError):
                self.abgleich(bericht={**self.bericht, feld: wert})

    def test_geaenderte_bindung_und_doppelte_schluessel(self):
        with self.assertRaises(ValueError):
            w.bindung(w.STAND.read_bytes() + b" ")
        for text in ['{"ok":true,"ok":true}', '{"ok":NaN}', '{"ok":Infinity}']:
            with self.assertRaises(ValueError):
                w.lesen(text)

    def test_ohne_zugewiesenen_erfolgreichen_job_kein_neuabgleich(self):
        fälle = self.abgleich()
        for feld, wert in [("id", 0), ("head_sha", "0"*40), ("run_attempt", 2),
                           ("status", "queued"), ("conclusion", "cancelled")]:
            job = {**self.stand["job"], feld: wert, "steps": []}
            with self.subTest(feld=feld), self.assertRaisesRegex(ValueError, "Auftrag"):
                w.protokoll(self.stand, fälle, job, b"")
        with self.assertRaisesRegex(ValueError, "Paketschritt"):
            w.protokoll(self.stand, fälle, dict(self.stand["job"], steps=[]), b"")
        for job, log in ((None, b"leer"), ({}, None)):
            with self.assertRaises(ValueError):
                w.prüfen(self.wurzel, job, log)

    def test_geaenderter_letzter_eintrag_keine_teilausgabe(self):
        with tempfile.TemporaryDirectory() as d:
            for pfad in self.stand["quellen"]:
                z = Path(d, pfad)
                z.parent.mkdir(parents=True, exist_ok=True)
                z.write_bytes((self.wurzel / pfad).read_bytes())
            z.write_bytes(z.read_bytes() + b" ")
            p = subprocess.run([sys.executable, "-IB", w.__file__, "--wurzel", d, "--zeilen"],
                               capture_output=True)
            self.assertNotEqual(p.returncode, 0)
            self.assertEqual(p.stdout, b"")
            self.assertIn("Anderer Stand", p.stderr.decode())


if __name__ == "__main__":
    unittest.main()
