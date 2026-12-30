from copy import deepcopy
import re
import unittest

import gestaltungsstationen as n


class Gestaltungsstationen(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.gruppen = [n.laden(q) for q in n.QUELLEN]
        cls.stufen = n.laden(n.STUFEN)["eintraege"]
        cls.daten = n.daten()

    def test_einbettungen(self):
        self.assertEqual(len(self.daten), 95)
        for i, path in enumerate(n.ZIELE, 1):
            self.assertEqual(path.read_bytes(), n.erzeugen(self.daten, i).encode())

    def station(self, code):
        return next(t for t in self.daten if t["code"] == code)

    def test_beobachtung_auch_ohne_wolke(self):
        t = self.station("BG.1.A.2.2c")
        self.assertIn("Wolke weg", t["beispiel"])
        self.assertRegex(t["auftrag"], r"Wolke.*zu sehen.*Dach.*ohne Wolke")
        self.assertNotIn("Skizziere die Wolke auf jedem Foto", t["auftrag"])

    def test_karussell_mit_zwei_zahnzahlen(self):
        t = self.station("TTG.2.B.1.4d")
        text = t["beispiel"]
        self.assertRegex(text, r"Motor.*\d+ Zähnen.*\d+ Zähnen am Drehteller")
        self.assertRegex(text, r"zweimal.*einmal")
        motor, teller, vorbei = map(int, re.findall(r"(\d+) Zähne", text))
        self.assertGreater(teller, motor)
        self.assertEqual(2 * motor, vorbei)
        self.assertEqual(vorbei, teller)
        self.assertTrue(any(f"{motor} und {teller} Zähnen" in idee for idee in t["ideen"]))

    def test_zwei_berge_mit_eigenem_umriss(self):
        t = self.station("TTG.2.D.1.1a")
        self.assertRegex(t["auftrag"], r"zwei Blätter.*auf jedes Blatt einen Berg.*beide Berge")

    def test_flechtmuster_wechselt_in_jeder_reihe(self):
        t = self.station("TTG.2.D.1.4a")
        self.assertIn("vier Streifen quer", t["auftrag"])
        fehler, korrektur = t["beispiel"].split(".", 1)
        self.assertIn("ersten beiden Reihen", fehler)
        starts = re.findall(r"\b(?:oben|unten)\b", korrektur)
        self.assertEqual(len(starts), 4)
        self.assertEqual(starts[0], "oben")
        for vorher, danach in zip(starts, starts[1:]):
            self.assertNotEqual(vorher, danach)

    def test_schwammdruck_mit_zweiter_probe(self):
        t = self.station("TTG.2.D.1.5a")
        self.assertIn("vier Ränder", t["merkmal"])
        self.assertRegex(t["beispiel"], r"zweiten.*weniger Farbe.*vier Ränder")

    def test_beide_fransenplaene_enden_vor_der_linie(self):
        t = self.station("TTG.2.E.1.2a")
        self.assertIn("Nur die Lehrperson schneidet", t["auftrag"])
        for idee in t["ideen"]:
            with self.subTest(idee=idee):
                self.assertRegex(idee, r"kurz vor der .*Linie")

    def test_keine_fremden_oder_doppelten_stufen(self):
        for code in ("BG.1.A.2.2d", "BG.1.B.1.1z", "TTG.2.B.1.2a", self.gruppen[0][1]["code"]):
            self.falsch(code=code)

    def falsch(self, **werte):
        g = deepcopy(self.gruppen)
        g[0][0].update(werte)
        with self.assertRaises(ValueError):
            n.prüfen(g, self.stufen)

    def test_stufen_mit_zwei_straengen(self):
        index = n.index(self.stufen)
        for stem in ["BG.1.B.1.", "BG.1.A.2."]:
            for s in ["1a", "2a"]:
                self.assertIn(stem + s, index)
            self.assertNotIn(stem + "a", index)

    def test_vertauschter_oder_fehlender_bereich(self):
        for a, b in [(0, 1), (2, 3), (1, 4), (3, 5)]:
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

    def test_getrennte_schritte(self):
        t = self.daten[0]
        for a, b in [("wissen", "auftrag"), ("schritt", "beispiel"), ("frage", "wechsel"), ("wechsel", "pruefen")]:
            self.falsch(**{a: t[b]})

    def test_felder_mit_eigenem_inhalt(self):
        for f in ("titel", "auftrag", "frage", "wechsel"):
            self.falsch(**{f: self.daten[1][f].swapcase()})
        self.falsch(begriff="Abwesendes Wort")
        self.falsch(geheim="unerlaubt")

    def test_abweichende_antworten(self):
        for a in (["Geh", "GEH"], ["Eins"], ["rot", "blau", "grün"], ["Zwei", "2"], ["a", "é" * 301]):
            self.falsch(antworten=a)

    def test_ideen_und_kriterium(self):
        for f in (None, "A", [], ["a"], ["a", "a."], ["a", "b" * 113], list(reversed(self.daten[1]["ideen"]))):
            self.falsch(ideen=f)
        for s in ("Beobachte das.", self.daten[0]["frage"], self.daten[1]["merkmal"]):
            self.falsch(merkmal=s)

    def test_weitere_formulierungen(self):
        for f in (None, [], ["Ja", "ja."], ["a"] * 4, [self.daten[0]["antworten"][0].lower()]):
            self.falsch(varianten=f)

    def test_steuerzeichen_und_code(self):
        for inhalt in ('"""#', r"\#(1)", "a\u202eb", "a\u0000b", "a\nb", "a" * 851, " ", ""):
            self.falsch(auftrag=inhalt)

    def test_quellen_nur_zu_passenden_stationen(self):
        n.fachquellen(n.laden(n.NACHWEIS), self.daten)
        for a in ({}, {"BG.1.A.2.2d": ["https://example.org"]}, {"BG.1.A.1.a": []}):
            with self.assertRaises(ValueError):
                n.fachquellen(a, self.daten)

    def test_unsichere_oder_doppelte_links(self):
        for urls in (["http://example.org"], ["https://"], ["https://a@b.ch"], ["https://a b.ch"],
                     ["https://a.ch"] * 2, ["file:///ziel"]):
            with self.assertRaises(ValueError):
                n.fachquellen({"BG.1.A.1.a": urls}, self.daten)


if __name__ == "__main__":
    unittest.main()
