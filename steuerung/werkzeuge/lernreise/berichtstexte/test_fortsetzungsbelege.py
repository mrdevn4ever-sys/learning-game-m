"""Gegenproben der Belegzuordnung ohne Jobprotokolle und ohne Netzwerk."""
from collections import Counter, defaultdict
from hashlib import sha256
from pathlib import Path
import re
import unittest

from jsonschema import Draft202012Validator, FormatChecker

import fortsetzung as f
from testquellen import kopie
import verlauf as v
import wahl as w

WURZEL = Path(__file__).resolve().parents[4]


class Fortsetzungsbelege(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.stand = v.aktuell()
        cls.d = w.laden(kopie(cls, WURZEL, cls.stand), cls.stand)
        cls.zeilen = f.ergaenzen(cls.stand, cls.d)
        cls.regeln = [z for z in cls.zeilen if z["ergebnis"] == "passed"]

    def test_drei_offene_verwendungen_pro_regel(self):
        schema = Draft202012Validator(w.lesen(self.d["belegstatus.schema.json"]), format_checker=FormatChecker())
        stellen = defaultdict(dict)
        for z in self.zeilen:
            schema.validate(z)
            g = z["geltungsbereich"]
            self.assertEqual(g["kandidat"], "3a9e3426ba2f4af3a03652ac4696834cf18fb9dc")
            ort, ziel = g["ziel"].split(" · ", 1)
            verwendung = ziel if z["ergebnis"] == "open" else "Regel"
            self.assertNotIn(verwendung, stellen[ort])
            stellen[ort][verwendung] = z["claim"]
            if verwendung == "Regel":
                self.assertEqual((z["verfahren"], z["ergebnis"]), ("regeltest", "passed"))
                self.assertEqual((g["ausfuehrungsort"], g["population"]), ("adapter", "synthetisch"))
                self.assertEqual(z["herkunft"]["digestBericht"], self.stand["logSHA256"])
                test = g["pruefsatz"].split(".")[0] + ".swift"
                self.assertEqual(z["herkunft"]["digestPruefsatz"], sha256(self.d[test]).hexdigest())
            else:
                self.assertEqual(z["verfahren"], "none")
                self.assertNotIn("fallzahlen", z)
        self.assertEqual(len(stellen), 28)
        self.assertEqual(len(self.zeilen), 112)
        for nutzungen in stellen.values():
            self.assertEqual(set(nutzungen), {"Regel", "Anzeige auf dem iPad", "Sprachausgabe", "Darstellung im PDF"})
            self.assertEqual(len(set(nutzungen.values())), 1)

    def test_utf8_intervall_bezeichnet_nur_den_geprueften_teil(self):
        anker = defaultdict(set)
        for z in self.regeln:
            g = z["geltungsbereich"]
            ort, _ = g["ziel"].split(" · ", 1)
            m = re.fullmatch(r"(.+)#L(\d+)\.C(\d+)\.UTF8-(\d+)-(\d+)", ort)
            self.assertIsNotNone(m)
            pfad = m[1]
            self.assertIn(pfad, self.stand["quellen"])
            roh = self.d[Path(pfad).name]
            zeile, spalte, start, ende = map(int, m.groups()[1:])
            self.assertEqual(sha256(roh).hexdigest(), g["digestArtefakt"])
            self.assertEqual(roh[start:ende].decode(), z["claim"])
            self.assertEqual(roh.count(b"\n", 0, start) + 1, zeile)
            self.assertEqual(start - roh.rfind(b"\n", 0, start), spalte)
            anker[z["claim"]].add(zeile)
        self.assertEqual(anker["Hinweis zur Antwortform angefragt."], {50, 134})
        self.assertEqual(anker["Übung zur Antwortform angefragt."], {51, 137})
        self.assertEqual(anker["Nach der ersten Abgabe · "], {132})
        self.assertEqual(anker["morgen"], {113})
        self.assertEqual(anker["Decke das Beispiel zu. "], {78})
        self.assertNotIn("Der eingegebene Text wird nicht gespeichert.", anker)
        self.assertNotIn("Ton gestartet und Lesefassung geöffnet", anker)
        self.assertNotIn("Lies den Tipp noch einmal. Was kannst du als Erstes tun?", anker)

    def test_faelle_pro_methode_und_teiltext(self):
        anzahl = Counter()
        frist = {}
        for z in self.regeln:
            test = z["geltungsbereich"]["pruefsatz"]
            anzahl[test] += 1
            n = z["fallzahlen"]["erwartet"]
            self.assertEqual(z["fallzahlen"], dict(erwartet=n, ausgefuehrt=n, bestanden=n,
                                                   gescheitert=0, unentschieden=0, uebersprungen=0))
            if test == f.FRIST:
                frist[z["claim"]] = n
            else:
                self.assertEqual(n, {f.FORM: 18, f.VORSCHLAG: 124, f.BESUCH: 1, f.RUNDE: 1,
                                     f.ZUGANG: 12, f.UHR: 2}[test])
        self.assertEqual(anzahl, {f.FORM: 7, f.VORSCHLAG: 8, f.BESUCH: 3, f.RUNDE: 2,
                                 f.ZUGANG: 2, f.FRIST: 5, f.UHR: 1})
        self.assertEqual(frist, {"morgen": 3, "drei Tagen": 3, "zwei Tagen": 3, "heute": 9, "jetzt fällig": 12})
        self.assertEqual(sum(frist.values()), 30)

    def test_fremde_belege_und_geaenderte_quellen(self):
        for feld, fremd in [("produkt", "0" * 40), ("logSHA256", "f" * 64), ("pakete", 2413),
                            ("job", dict(self.stand["job"], run_attempt=2))]:
            with self.subTest(feld=feld), self.assertRaises(ValueError):
                f.ergaenzen(dict(self.stand, **{feld: fremd}), self.d)
        for name in ("Freiheft", "Kapitelschritt", "Modulfrage", "Sprachjournal", "Sprachmittlung",
                     "FreiheftTests", "KapitelschrittTests", "SprachjournalTests"):
            pfad = name + ".swift"
            with self.subTest(pfad=pfad), self.assertRaises(ValueError):
                f.ergaenzen(self.stand, {**self.d, pfad: self.d[pfad] + b" "})

    def test_ohne_oder_mit_doppeltem_kontext_keine_zuordnung(self):
        for name, _, _, teil, _, kontext in f.stellen():
            roh = self.d[name]
            muster = (kontext or teil).encode()
            self.assertEqual(roh.count(muster), 1)
            for neu in (roh.replace(muster, b""), roh + muster):
                with self.subTest(datei=name, wort=teil, länge=len(neu)), self.assertRaises(ValueError):
                    f.fundstelle(self.stand, {**self.d, name: neu}, name, teil, kontext)

    def test_ausgelassener_oder_doppelter_pruefsatz(self):
        for test in f.PROBEN:
            klasse, methode = test.split(".")
            name = klasse + ".swift"
            roh = self.d[name]
            anfang = ("@Test func " + methode + "() throws {").encode()
            for neu in (roh.replace(anfang, b""), roh + anfang):
                with self.subTest(test=test), self.assertRaisesRegex(ValueError, "Prüfsatz"):
                    f.ergaenzen(self.stand, {**self.d, name: neu})


if __name__ == "__main__":
    unittest.main()
