"""Prüft Zuordnung, Vorlagen und Swift-Blöcke. Kein Urteil über Lernwirkung."""
from collections import Counter
import json
from pathlib import Path
import re
import unittest


PRODUKT = Path(__file__).resolve().parents[2]
ORT = PRODUKT / "inhalte/lernreise"
QUELLE = PRODUKT / "Packages/Sources/TaskEngine"
REGISTER = PRODUKT.parent / "docs/lehrplan/primarstufe/D.json"
FELDER = set("code ziel stoff auftrag tipp schritt weg stoff2 wechsel bruecke vergleich rueckfrage grenze".split())
TEILE = {"verstehen": ("12", 46), "ausdruck": ("34", 60), "sprache": ("56", 42)}


def eindeutig(paare):
    x = dict(paare)
    if len(paare) != len(x):
        raise ValueError("Schlüssel doppelt")
    return x


def lesen(datei):
    return json.loads(datei.read_text(encoding="utf-8"), object_pairs_hook=eindeutig)


class DeutschpaarTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.teile = {k: lesen(ORT / f"deutschpaar-{k}-v1.json") for k in TEILE}
        cls.paare = [b for teil in cls.teile.values() for b in teil]
        cls.alt = [s for name in ("deutsch-sprechen", "deutsch-schreiben", "deutsch-verstehen",
                                "parallel-deutsch", "zusatz-sprache")
                   for s in lesen(ORT / f"{name}-v1.json") if s["code"].startswith("D.")]

    def test_eine_einbettung_je_teil(self):
        for k, (gruppen, n) in TEILE.items():
            self.assertEqual(len(self.teile[k]), n)
            self.assertTrue(all(b["code"][2] in gruppen for b in self.teile[k]))
            text = (QUELLE / f"Deutschpaar{k.capitalize()}.swift").read_text(encoding="utf-8")
            fund = re.findall(rf'    static let {k}V1 = #"""\n(.*?)\n"""#', text, re.S)
            self.assertEqual(len(fund), 1)
            self.assertEqual(json.loads(fund[0], object_pairs_hook=eindeutig), self.teile[k])

    def test_keine_fehlenden_oder_doppelten_stufen(self):
        neu = Counter(s["code"] for s in self.paare)
        self.assertEqual(len(neu), 148)
        self.assertEqual(neu, Counter(s["code"] for s in self.alt))
        self.assertEqual(Counter(s["klasse"] for s in self.alt), {1: 35, 2: 30, 3: 22, 4: 20, 5: 21, 6: 20})
        self.assertEqual(Counter(s["code"][2] for s in self.paare), dict(zip("123456", (22, 24, 21, 39, 18, 24))))
        for kanton in ("LU", "BE"):
            codes = set()
            for zeile in lesen(REGISTER)["eintraege"]:
                if zeile["kanton"] != kanton:
                    continue
                self.assertTrue(zeile["seiten"])
                self.assertTrue(zeile["url"].startswith(f"https://{kanton.lower()}.lehrplan.ch/"))
                for buchstabe in zeile["stufen1"] + zeile["stufen2"]:
                    codes.add(zeile["code"] + "." + buchstabe)
            self.assertEqual(neu, Counter(codes))

    def test_vorlagen_neu_und_nur_einmal(self):
        def norm(text):
            return " ".join(text.lower().split())

        alt = {norm(b[k]) for b in self.alt for k in ("impuls", "auftrag", "wechsel", "beispiel", "frage")
               if b.get(k)}
        neu = set()
        for b in self.paare:
            for k in ("stoff", "stoff2"):
                text = norm(b[k])
                self.assertNotIn(text, alt | neu, b["code"])
                neu.add(text)
            self.assertNotEqual(b["auftrag"], b["wechsel"])
        self.assertEqual(len(neu), 296)

    def test_balken_und_sprechversuch(self):
        register = {b["code"]: b for b in self.paare}
        balken = register["D.2.B.1.g"]
        for aufgabe, lösung, wert, marken in [
            ("stoff", "weg", 5, ("Mai", "Juni", "Juli")),
            ("stoff2", "vergleich", 2, ("Montag", "Mittwoch", "Freitag")),
        ]:
            for marke in marken:
                fund = re.search(rf"{marke} (▰+)", balken[aufgabe])
                self.assertIsNotNone(fund)
                anzahl = len(fund[1]) * wert
                self.assertIn(f"{marke} {anzahl}", balken[lösung])
        self.assertIn("zehn Minuten", balken["stoff2"])
        self.assertIn("fünf", balken["stoff2"])
        drehen = register["D.3.B.1.d"]
        self.assertIn("neun Sekunden", drehen["stoff2"])
        self.assertIn("viereckige fünf", drehen["stoff2"])
        self.assertIn("Kreis mit einer 9", drehen["vergleich"])
        self.assertIn("Viereck mit einer 5", drehen["vergleich"])

    def test_lesbare_felder_und_getrennte_loesungen(self):
        for b in self.paare:
            with self.subTest(code=b["code"]):
                self.assertEqual(set(b), FELDER)
                self.assertEqual(len(set(b.values())), len(b))
                self.assertTrue(b["ziel"].startswith("Du "))
                self.assertTrue(b["rueckfrage"].endswith("?"))
                for k, text in b.items():
                    self.assertIsInstance(text, str)
                    self.assertTrue(text.strip() and text == text.strip())
                    self.assertLessEqual(len(text), 450 if k in ("stoff", "stoff2") else 350)
                    self.assertNotRegex(text, r"ß|[;\x00-\x1f]|https?://|<[a-zA-Z/]|\\")
                for k in ("stoff", "auftrag", "tipp", "schritt"):
                    self.assertNotIn(b["weg"], b[k])
                for k in ("stoff2", "wechsel", "bruecke"):
                    self.assertNotIn(b["vergleich"], b[k])


if __name__ == "__main__":
    unittest.main()
