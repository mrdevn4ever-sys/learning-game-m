from copy import deepcopy
import unittest

import zusatzstationen as z


class Zusatzstationen(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.gruppen = [z.laden(p) for p in z.QUELLEN]
        cls.plan = z.fassungen()
        cls.quellen = z.laden(z.NACHWEIS)

    def test_eingebettete_daten(self):
        daten = z.daten()
        self.assertEqual(len(daten), 88)
        self.assertEqual({t["code"] for t in daten} - z.MEDIEN, z.VORSCHLÄGE)
        for i, p in enumerate(z.ZIELE, 1):
            self.assertEqual(p.read_bytes(), z.erzeugen(self.gruppen[i - 1], i).encode())

    def test_beide_profile_und_unterschiedliche_fremdsprachen(self):
        index = z.index(self.plan)
        lu, be = ({c for c, x in index.items() if k in x} for k in ("LU", "BE"))
        self.assertEqual((len(lu - z.MEDIEN), len(be - z.MEDIEN), len((lu & be) - z.MEDIEN)), (73, 74, 62))
        self.assertEqual({c[:4] for c in lu - be}, {"FS1E", "FS2F"})
        self.assertEqual({c[:4] for c in be - lu}, {"FS1F", "FS2E"})

    def falsch(self, gesucht, **fehler):
        gruppen = deepcopy(self.gruppen)
        s = next(t for g in gruppen for t in g if t["code"] == gesucht)
        s.update(fehler)
        with self.assertRaises(ValueError):
            z.prüfen(gruppen, self.plan, self.quellen)

    def test_klassen_und_vorgriffe(self):
        for c, klasse in [("MI.2.1.f", 4), ("MI.1.2.a", 3), ("FS2E.5.D.1.a", 4), ("D.2.A.1.b", True)]:
            self.falsch(c, klasse=klasse)

    def test_keine_fremden_stufen(self):
        for ersatz in ("NMG.1.1.a", "MI.2.1.d", "NMG.4.4.c", "BS.4.B.1.4d"):
            self.falsch("NMG.1.1.b", **{"code": ersatz})

    def test_kantonale_herkunft_und_blatt(self):
        for code in ("FS1F.5.D.1.a", "MI.1.2.a", "NMG.8.4.c"):
            q = deepcopy(self.quellen)
            q[code]["quellen"] = [x.split("#")[0] + "#page=99" for x in q[code]["quellen"]]
            with self.assertRaises(ValueError):
                z.prüfen(self.gruppen, self.plan, q)
        for k in ("LU", "BE"):
            p = deepcopy(self.plan)
            next(x for x in p if x["kanton"] == k and x["code"] == "MI.1.2")["seiten"] = [99]
            with self.assertRaises(ValueError):
                z.index(p)

    def test_getrennte_fachmerkmale(self):
        self.falsch("FS1F.5.D.1.a", wort="fremdes Beispiel")
        self.falsch("NMG.11.3.c", befund="")
        self.falsch("MI.1.2.c", vorwissen="")
        self.falsch("MU.6.A.1.2a", motiv="CDEFGABB")
        self.falsch("BS.4.B.1.4d", folge=["Ziel"] * 3)
        self.falsch("BG.2.B.1.4a", ideen=["Gleich", "Gleich"])
        self.falsch("TTG.1.B.2.b", merkmal="So.")

    def test_keine_doppelten_antworten_oder_vorbelegten_texte(self):
        self.falsch("MI.1.2.a", antworten=["Grau", "GRAU."])
        self.falsch("MI.2.2.b", varianten=["6"])
        self.falsch("MI.1.2.c", varianten=["Freitag", "Freitag."])
        self.falsch("NMG.1.1.b", richtig=False)
        self.falsch("D.2.B.1.c", tipp="https://example.org/")

    def test_gruppen_und_loesungspositionen(self):
        for g in self.gruppen:
            self.assertEqual({t["richtig"] for t in g}, {0, 1})
        with self.assertRaises(ValueError):
            z.prüfen(self.gruppen[:-1], self.plan, self.quellen)
        g = deepcopy(self.gruppen)
        g[2][2], g[1][2] = g[1][2], g[2][2]
        with self.assertRaises(ValueError):
            z.prüfen(g, self.plan, self.quellen)
