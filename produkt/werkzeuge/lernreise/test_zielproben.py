from copy import deepcopy
import unittest
import zielproben as z


class Zielprobe(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.katalog = z.laden()

    def test_alle_drei_bereiche_und_identische_app_daten(self):
        alle = z.prüfen(self.katalog)
        self.assertEqual([len(g) for g in alle], [48, 43, 56])
        for i, (g, datei) in enumerate(zip(alle, z.SWIFT, strict=True), 1):
            self.assertEqual(z.quelle(i, g).encode(), datei.read_bytes())
        paare = [f[1:3] for g in alle for ziel in g for f in ziel["fragen"]]
        self.assertEqual(len(paare), 441)
        self.assertEqual(sum(z.zahl(a) is not None for a, _ in paare), 95)

    def test_keine_verwechslung_von_ziel_und_aufgabe(self):
        for änderung in ("bereich", "ziel", "doppelt", "reihenfolge", "viertens"):
            g = deepcopy(self.katalog)
            if änderung == "bereich":
                g.pop()
            elif änderung == "ziel":
                g[2].pop(0)
            elif änderung == "doppelt":
                g[0][0] = g[0][1]
            elif änderung == "reihenfolge":
                g[1].reverse()
            else:
                g[2][3]["fragen"].append(g[1][4]["fragen"][0])
            with self.assertRaises(ValueError):
                z.prüfen(g)

    def test_eindeutige_antworten(self):
        for a, b in [("2", "+2"), ("1’000", "1000"), ("001", "1"), ("55", "elf"),
                     ("Ball.", "BALL!"), ("9" * 30, "7")]:
            g = deepcopy(self.katalog)
            g[0][0]["fragen"][0][1:3] = [a, b]
            with self.assertRaises(ValueError):
                z.prüfen(g)

    def test_keine_eingebetteten_dubletten_oder_modulfragen(self):
        alt = z.basis.laden()["Welt"][5]["fragen"][0][0]
        _, test = z.basis.sammle()
        for text in (alt, next(iter(test)), self.katalog[1][0]["fragen"][2][0]):
            g = deepcopy(self.katalog)
            g[0][0]["fragen"][0][0] = text
            with self.assertRaises(ValueError):
                z.prüfen(g)

    def test_leere_oder_verraeterische_hilfen(self):
        for wert in ("", " http", "http://example.org", "kurz", "Zeile\nzwei", "Doppel  leer",
                     self.katalog[1][0]["fragen"][2][1], self.katalog[1][0]["fragen"][2][4]):
            g = deepcopy(self.katalog)
            g[1][0]["fragen"][2][3] = wert
            with self.assertRaises(ValueError):
                z.prüfen(g)

    def test_zahlen_mit_und_ohne_trenner(self):
        for s in ("1200", "1 200", "1’200", "1\u202f200", "1\u2009200", "+1200"):
            self.assertEqual(z.zahl(s), 1200)
        for s in ("1\n200", "1\t200", "1  200", "12’00", "1,200", "1.2", "− 1"):
            self.assertIsNone(z.zahl(s))
        self.assertEqual(z.zahl("−1"), -1)
