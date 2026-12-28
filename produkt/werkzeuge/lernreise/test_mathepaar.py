"""Materialabgleich für offene Matheaufgaben. Keine fachliche Abnahme."""
from collections import Counter
from fractions import Fraction
import json
from pathlib import Path
import re
import unittest


PRODUKT = Path(__file__).resolve().parents[2]
ORT = PRODUKT / "inhalte" / "lernreise"
QUELLE = PRODUKT / "Packages" / "Sources" / "TaskEngine"
REGISTER = PRODUKT.parent / "docs" / "lehrplan" / "primarstufe" / "MA.json"
FELDER = set("code ziel auftrag tipp schritt weg wechsel vergleich grenze bruecke rueckfrage".split())


def eindeutig(paare):
    wert = dict(paare)
    if len(wert) != len(paare):
        raise ValueError("Schlüssel doppelt")
    return wert


def lade(pfad):
    return json.loads(pfad.read_text(encoding="utf-8"), object_pairs_hook=eindeutig)


class MathepaarTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.teile = {}
        cls.paare = {}
        for name in ("zahlen", "formen", "daten"):
            cls.teile[name] = lade(ORT / f"mathepaar-{name}-v1.json")
            cls.paare.update({b["code"]: b for b in cls.teile[name]})
        cls.alt = [b for datei in ("stationen-zahlen", "stationen-formen", "stationen-daten", "parallel-mathe")
                   for b in lade(ORT / f"{datei}-v1.json")]

    def test_originale_und_swift_sind_gleich(self):
        for n, (name, anzahl) in enumerate(zip(("zahlen", "formen", "daten"), (69, 60, 52)), 1):
            daten = self.teile[name]
            self.assertEqual(len(daten), anzahl)
            self.assertTrue(all(b["code"].startswith(f"MA.{n}.") for b in daten))
            quelle = (QUELLE / f"Mathepaar{name.capitalize()}.swift").read_text(encoding="utf-8")
            muster = rf'    static let {name}V1 = #"""\n(.*?)\n"""#'
            fund = re.findall(muster, quelle, re.S)
            self.assertEqual(len(fund), 1)
            self.assertEqual(json.loads(fund[0], object_pairs_hook=eindeutig), daten)

    def test_alle_primarstufen_je_ausgabe_und_eine_station_je_code(self):
        self.assertEqual(len(self.paare), 181)
        self.assertEqual(Counter(s["code"] for s in self.alt), Counter(self.paare.keys()))
        self.assertEqual(Counter(s["klasse"] for s in self.alt), {1: 42, 2: 30, 3: 27, 4: 24, 5: 29, 6: 29})
        for k in ("LU", "BE"):
            codes = set()
            for eintrag in lade(REGISTER)["eintraege"]:
                if eintrag["kanton"] == k:
                    self.assertTrue(eintrag["seiten"])
                    self.assertEqual(eintrag["url"], f"https://{k.lower()}.lehrplan.ch/container/{k}_DE_Fachbereich_MA.pdf")
                    for stufe in eintrag["stufen1"] + eintrag["stufen2"]:
                        codes.add(eintrag["code"] + "." + stufe)
            self.assertEqual(set(self.paare), codes)

    def test_jede_aufgabe_eigenstaendig_und_jeder_vergleich_gesondert(self):
        alt = {s[k].strip().casefold() for s in self.alt for k in ("auftrag", "wechsel", "frage", "beispiel")}
        neu = set()
        for c, b in self.paare.items():
            with self.subTest(code=c):
                self.assertEqual(set(b), FELDER)
                self.assertTrue(b["ziel"].startswith("Du "))
                self.assertEqual(len(set(b.values())), len(b))
                for schlüssel in ("bruecke", "rueckfrage"):
                    self.assertLessEqual(len(b[schlüssel]), 200)
                for text in b.values():
                    self.assertIsInstance(text, str)
                    self.assertTrue(text.strip() and text == text.strip())
                    self.assertLessEqual(len(text), 380)
                    self.assertNotRegex(text, r"ß|[;\x00-\x1f]|https?://|<[a-zA-Z/]|\\")
                for k in ("auftrag", "wechsel"):
                    text = b[k].casefold()
                    self.assertNotIn(text, alt | neu)
                    neu.add(text)
                for k in ("weg", "vergleich"):
                    for verdeckt in ("auftrag", "wechsel", "tipp", "schritt", "bruecke"):
                        self.assertNotIn(b[k], b[verdeckt])
        self.assertEqual(len(neu), 362)
        self.assertEqual(len({b["bruecke"] for b in self.paare.values()}), 181)
        self.assertEqual(len({b["rueckfrage"] for b in self.paare.values()}), 181)
        self.assertTrue(all(b["rueckfrage"].endswith("?") for b in self.paare.values()))

    def test_stichproben_zu_den_rechenwegen(self):
        treppe = self.paare["MA.1.C.2.f"]
        self.assertIn("drei Punkten mehr", treppe["auftrag"])
        self.assertIn(f"{sum(range(3, 16, 3))} Punkte", treppe["weg"])
        self.assertIn(str(sum(range(1, 8, 2))), treppe["vergleich"])
        bruch = self.paare["MA.1.A.2.g"]
        werte = {n: Fraction(x) for n, x in zip("ABC", ["3/5", "3/4", "7/10"])}
        self.assertIn(", ".join(sorted(werte, key=werte.get)), bruch["weg"])
        mitte = (Fraction(1, 2) + Fraction(3, 4)) / 2
        self.assertIn(str(mitte), bruch["vergleich"])
        self.assertIn(str(mitte - Fraction(1, 2)), bruch["vergleich"])
        rechteck = self.paare["MA.2.B.1.g"]
        for umfang, teil, einheit in [(20, "weg", "m²"), (14, "vergleich", "cm²")]:
            flächen = [breite * (umfang // 2 - breite) for breite in range(1, umfang // 4 + 1)]
            self.assertIn(f"{max(flächen)} {einheit}", rechteck[teil])
        mass = self.paare["MA.3.B.1.f"]
        for zahl, teil in [(10, "weg"), (20, "weg"), (5, "vergleich")]:
            differenz = zahl * (Fraction("25.4") - Fraction("25.0"))
            self.assertIn(f"{differenz} mm", mass[teil])
        säcke = self.paare["MA.3.A.2.g"]["vergleich"]
        voll, rest = divmod(3000, 400)
        self.assertIn(f"{voll * 400:,} g".replace(",", "'"), säcke)
        self.assertIn(f"{400 - rest} g", säcke)


if __name__ == "__main__":
    unittest.main()
