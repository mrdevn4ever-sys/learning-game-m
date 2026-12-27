from copy import deepcopy
import unittest

import sprachstationen as l


class Sprachstationen(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.gruppen = [l.laden(q) for q in l.QUELLEN]
        cls.stufen = l.laden(l.STUFEN)["eintraege"]

    def test_daten_und_einbettungen(self):
        self.assertEqual(len(l.daten()), 201)
        for k, ziel in l.ZIELE.items():
            self.assertEqual(l.erzeugen(k).encode(), ziel.read_bytes())

    def falsch(self, i, **änderung):
        kopie = deepcopy(self.gruppen)
        kopie[i][0].update(änderung)
        with self.assertRaises(ValueError):
            l.prüfen(kopie, self.stufen)

    def test_kanton_und_sprache(self):
        for i in range(4):
            self.falsch(i, code=self.gruppen[(i + 1) % 4][0]["code"])

    def test_klassen_einschliesslich_orientierung(self):
        for i in range(4):
            self.falsch(i, klasse=6 if i < 2 else 4)
            self.falsch(i, klasse=True)

    def test_fremde_und_doppelte_codes(self):
        self.falsch(0, code="FS1E.1.C.1.a")
        self.falsch(1, code=self.gruppen[1][1]["code"])
        self.falsch(2, code="FS2E.6.C.1.y")

    def test_originalquellen_und_seiten(self):
        for k in l.PROFILE:
            for feld, fehler in [("kanton", "XY"), ("url", "x"), ("ausgabe", "2022"), ("seiten", [0])]:
                d = deepcopy(self.stufen)
                next(i for i in d if i["code"].startswith(k))[feld] = fehler
                with self.assertRaises(ValueError):
                    l.stufenindex(k, d)

    def test_wortkarte_braucht_einen_ausdruck_aus_dem_text(self):
        self.falsch(0, wort="NotThisToken")
        self.falsch(1, sinn="")
        self.falsch(2, wort="«Hello»")
        self.falsch(3, impuls="«Bonjour»")

    def test_varianten_und_gegenwerte(self):
        self.falsch(0, zielsprache=1)
        self.falsch(0, richtig=False)
        self.falsch(0, varianten="Ein Wort")
        self.falsch(0, varianten=self.gruppen[0][0]["antworten"])
        self.falsch(0, antworten=["l’école", "l'école"])
        self.falsch(0, antworten=["Tu viens ?", "Tu viens?"])
        self.falsch(0, antworten=["36", "37"])
        self.falsch(0, antworten=["Cafe\u0301", "Café"])
        self.assertNotEqual(l.form("tu viens ?"), l.form("Tu viens."))
        self.assertNotEqual(l.form("l'école"), l.form("l'ecole"))

    def test_begrenzte_ausgaben(self):
        self.falsch(0, varianten=["é" * 301])
        self.falsch(0, antworten=["a", "\u2066b"])
        self.falsch(0, frage="Was heisst «hi?")
        self.falsch(1, tipp="«A «B» C»")
        self.falsch(2, wissen="Lies auf https://example.invalid weiter.")
        self.falsch(3, beispiel="ich@example.invalid")
        self.falsch(3, wechsel="Ein \\#(Ausdruck)")

    def test_nur_eigenstaendige_aufgaben(self):
        for k in ("titel", "impuls", "frage", "auftrag", "wechsel"):
            self.falsch(2, **{k: self.gruppen[0][0][k]})
        self.falsch(0, tipp=self.gruppen[0][0]["schritt"])

    def test_fehlende_gruppe_oder_aufgabe(self):
        for anzahl in range(4):
            with self.assertRaises(ValueError):
                l.prüfen(self.gruppen[:anzahl], self.stufen)
            kopie = deepcopy(self.gruppen)
            kopie[anzahl].pop()
            with self.assertRaises(ValueError):
                l.prüfen(kopie, self.stufen)
