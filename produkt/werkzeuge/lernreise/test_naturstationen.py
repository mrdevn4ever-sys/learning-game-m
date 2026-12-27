from copy import deepcopy
import unittest

import naturstationen as n


class Naturstationen(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.gruppen = [n.laden(q) for q in n.QUELLEN]
        cls.stufen = n.laden(n.STUFEN)["eintraege"]
        cls.daten = n.daten()

    def test_einbettungen(self):
        self.assertEqual(len(self.daten), 304)
        for i, path in enumerate(n.ZIELE, 1):
            self.assertEqual(path.read_bytes(), n.erzeugen(self.daten, i).encode())

    def test_keine_fremden_oder_doppelten_stufen(self):
        for code in ("NMG.1.1.b", "NMG.1.1.z", "NMG.4.4.1a", self.gruppen[0][1]["code"]):
            self.falsch(code=code)

    def falsch(self, **werte):
        g = deepcopy(self.gruppen)
        g[0][0].update(werte)
        with self.assertRaises(ValueError):
            n.prüfen(g, self.stufen)

    def test_stufen_mit_zwei_straengen(self):
        index = n.index(self.stufen)
        for stem in ["NMG.4.4.", "NMG.5.2."]:
            for s in ["1a", "2a"]:
                self.assertIn(stem + s, index)
            self.assertNotIn(stem + "a", index)

    def test_vertauschter_oder_fehlender_bereich(self):
        for a, b in [(0, 1), (2, 3), (5, 6), (7, 10), (8, 9)]:
            g = deepcopy(self.gruppen)
            g[a][0], g[b][0] = g[b][0], g[a][0]
            with self.assertRaises(ValueError):
                n.prüfen(g, self.stufen)
        with self.assertRaises(ValueError):
            n.prüfen(self.gruppen[:-1], self.stufen)

    def test_veraenderte_herkunft(self):
        for k in ("BE", "LU"):
            for feld, wert in [("url", "https://example.org/"), ("ausgabe", "2026-01-01"), ("orientierung", "q")]:
                z = deepcopy(self.stufen)
                next(t for t in z if t["kanton"] == k)[feld] = wert
                with self.assertRaises(ValueError):
                    n.index(z)

    def test_klassen_und_typen(self):
        for k in (6, 7, 0, True, 1.0):
            self.falsch(klasse=k)
        for nr in (False, -1, 2, "0", 0.0):
            self.falsch(richtig=nr)

    def test_drei_getrennte_schritte(self):
        t = self.daten[0]
        for a, b in [("impuls", "befund"), ("befund", "beispiel"), ("frage", "wechsel"), ("wechsel", "pruefen")]:
            self.falsch(**{a: t[b]})

    def test_felder_mit_eigenem_inhalt(self):
        for f in ("titel", "impuls", "befund", "frage", "wechsel"):
            self.falsch(**{f: self.daten[1][f].swapcase()})
        self.falsch(begriff="Abwesendes Wort")
        self.falsch(geheim="unerlaubt")

    def test_abweichende_antworten(self):
        for a in (["Geh", "GEH"], ["Eins"], ["rot", "blau", "grün"], ["Zwei", "2"], ["a", "é" * 301]):
            self.falsch(antworten=a)

    def test_steuerzeichen_und_code(self):
        for inhalt in ('"""#', r"\#(1)", "a\u202eb", "a\u0000b", "a\nb", "a" * 851, " ", ""):
            self.falsch(befund=inhalt)

    def test_varianten_getrennt_von_beiden_optionen(self):
        for k in ([], None, "Text", ["a", "b", "c", "d"], ["Ja", "ja."], ["A", "  A "],
                  [self.daten[0]["antworten"][1].lower().removesuffix(".")], ["a" * 601], ["."]):
            self.falsch(varianten=k)

    def test_quellen_nur_zu_passenden_stationen(self):
        n.fachquellen(n.laden(n.NACHWEIS), self.daten)
        for a in ({}, {"NMG.1.1.b": ["https://example.org"]}, {"NMG.1.1.a": []}):
            with self.assertRaises(ValueError):
                n.fachquellen(a, self.daten)

    def test_unsichere_oder_doppelte_links(self):
        for urls in (["http://example.org"], ["https://"], ["https://a@b.ch"], ["https://a b.ch"],
                     ["https://a.ch"] * 2, ["file:///ziel"]):
            with self.assertRaises(ValueError):
                n.fachquellen({"NMG.1.1.a": urls}, self.daten)


if __name__ == "__main__":
    unittest.main()
