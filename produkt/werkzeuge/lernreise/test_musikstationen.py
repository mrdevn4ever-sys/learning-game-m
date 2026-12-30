from copy import deepcopy
import unittest

import musikstationen as n


class Musikstationen(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.gruppen = [n.laden(q) for q in n.QUELLEN]
        cls.stufen = n.laden(n.STUFEN)["eintraege"]
        cls.daten = n.daten()

    def test_einbettungen(self):
        self.assertEqual(len(self.daten), 110)
        for i, path in enumerate(n.ZIELE, 1):
            self.assertEqual(path.read_bytes(), n.erzeugen(self.daten, i).encode())

    def station(self, code):
        return next(t for t in self.daten if t["code"] == code)

    def test_gefuehle_zu_zweit(self):
        t = self.station("MU.1.B.1.2c")
        self.assertEqual(t["motiv"][3:7], "----")
        self.assertRegex(t["wechsel"], r"Ein Kind spricht.*[Dd]as andere.*rät.*[Rr]ollen")

    def test_rap_und_marsch(self):
        t = self.station("MU.2.B.1.c")
        self.assertRegex(t["auftrag"], r"Rap mit gesprochenem Text")
        self.assertIn("Marsch nur mit Instrumenten", t["auftrag"])

    def test_bewegung_zu_den_spaeten_toenen(self):
        t = self.station("MU.3.B.1.f")
        self.assertEqual(t["motiv"][4:], "-C-E")
        self.assertRegex(t["wechsel"], r"letzten vier.*sechs und acht")

    def test_spiegeltanz_mit_fuehrungswechsel(self):
        t = self.station("MU.5.B.1.d")
        self.assertEqual(t["motiv"], "CEG--GDC")
        self.assertRegex(t["beispiel"], r"rechten Arm.*linken Arm.*zwei Schläge.*sechs.*G.*D und C")
        self.assertRegex(t["beispiel"], r"senkt.*linken Arm.*senke.*rechten")

    def test_bandinstrumente_und_einsaetze(self):
        t = self.station("MU.4.C.1.g")
        for instrument in ("E-Bass", "Keyboard"):
            self.assertIn(instrument, t["auftrag"])
        self.assertIn(f'{t["motiv"][0]} und {t["motiv"][4]}', t["beispiel"])

    def test_uebergang_zur_mitte(self):
        t = self.station("MU.5.C.1.c")
        self.assertEqual(t["motiv"][-1], "-")
        self.assertIn("Klatscht danach den ersten Schlag von B", t["schritt"])
        self.assertRegex(t["beispiel"], r"ersten Schlag von B klatschen.*zweiten patschen.*viermal.*acht Schlägen")

    def test_klopfer_beider_gruppen(self):
        t = self.station("MU.5.C.1.e")
        self.assertEqual(t["motiv"][2:4], "-G")
        self.assertEqual(t["motiv"][5:7], "D-")
        self.assertRegex(t["beispiel"], r"auf drei.*D auf sechs.*G auf vier.*auf sieben")

    def test_treppe_nach_der_pause(self):
        t = self.station("MU.6.B.1.b")
        self.assertEqual(t["motiv"][1], t["motiv"][4])
        self.assertEqual(t["motiv"][3::4], "--")
        self.assertRegex(t["auftrag"], r"fünften Feld.*gleich hoch.*zweite")
        self.assertRegex(t["beispiel"], r"F.*gleich hoch.*D.*tiefer.*E")

    def test_keine_fremden_oder_doppelten_stufen(self):
        for code in ("MU.2.A.1.b", "MU.1.B.1.1z", "MU.2.C.1.1a", self.gruppen[0][1]["code"]):
            self.falsch(code=code)

    def falsch(self, **werte):
        g = deepcopy(self.gruppen)
        g[0][0].update(werte)
        with self.assertRaises(ValueError):
            n.prüfen(g, self.stufen)

    def test_stufen_mit_zwei_straengen(self):
        index = n.index(self.stufen)
        for stem in ["MU.1.B.1.", "MU.2.C.1."]:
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

    def test_falsche_und_doppelte_tonfolgen(self):
        for f in (None, "CDE", [], "CDEFGCDE", "CC--CC--", "-CEGFGEE", "CDE-----",
                  "DECFB---", "DEF-C--F-", self.daten[1]["motiv"]):
            self.falsch(motiv=f)

    def test_weitere_formulierungen(self):
        for f in (None, [], ["Ja", "ja."], ["a"] * 4, [self.daten[0]["antworten"][0].lower()]):
            self.falsch(varianten=f)

    def test_steuerzeichen_und_code(self):
        for inhalt in ('"""#', r"\#(1)", "a\u202eb", "a\u0000b", "a\nb", "a" * 851, " ", ""):
            self.falsch(auftrag=inhalt)

    def test_quellen_nur_zu_passenden_stationen(self):
        n.fachquellen(n.laden(n.NACHWEIS), self.daten)
        for a in ({}, {"MU.2.A.1.b": ["https://example.org"]}, {"MU.1.A.1.a": []}):
            with self.assertRaises(ValueError):
                n.fachquellen(a, self.daten)

    def test_unsichere_oder_doppelte_links(self):
        for urls in (["http://example.org"], ["https://"], ["https://a@b.ch"], ["https://a b.ch"],
                     ["https://a.ch"] * 2, ["file:///ziel"]):
            with self.assertRaises(ValueError):
                n.fachquellen({"MU.1.A.1.a": urls}, self.daten)


if __name__ == "__main__":
    unittest.main()
