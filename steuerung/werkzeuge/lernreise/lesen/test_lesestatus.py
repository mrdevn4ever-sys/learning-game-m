"""Offene negative Gegenproben. Keine Prüfurteile über die Daten einer Schule."""
import unittest

from lesestatus import eingabe, erwartung, vergleichen, summe, tsv, zeilen, eindeutig


class Texte(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.daten = eingabe()
        cls.soll = list(erwartung(cls.daten))

    def test_pruefsatz(self):
        self.assertEqual(summe(tsv(self.daten)), "49de2f0c1e73d9098e57aa77477ec794d8d64230b81be3b47e71a42dbbd34db9")
        self.assertEqual(len(self.soll), 720)
        self.assertEqual(len({zeile["frage"] for zeile in self.soll}), 360)
        self.assertEqual(len({(z["kanton"], z["klasse"]) for z in self.soll}), 2)
        for u in range(3):
            self.assertEqual(sum(z["urteil"] == u for z in self.soll), 240)
        vergleichen(self.soll, self.soll)

    def test_offene_frage_mit_weg(self):
        for i, s in enumerate(self.soll):
            r = self.daten[(i % 360) // 3]
            self.assertEqual(s["antwort"].endswith(r[17]), s["urteil"] == 2)
            self.assertTrue(s["warum"].endswith(r[6]))
            self.assertEqual(s["quellfassung"], r[12])

    def test_fremdes_feld_je_position(self):
        for pos in (0, 1, 2, 359, 360, 719):
            for feld in self.soll[pos]:
                kaputt = self.soll.copy()
                z = kaputt[pos].copy()
                z[feld] = z[feld] + "?" if isinstance(z[feld], str) else z[feld] + 1
                kaputt[pos] = z
                with self.subTest(pos=pos, feld=feld), self.assertRaises(ValueError):
                    vergleichen(kaputt, self.soll)

    def test_typ(self):
        for wert in [False, 0.0, "0", None]:
            neu = self.soll.copy()
            neu[0] = dict(neu[0], urteil=wert)
            with self.assertRaises(ValueError):
                vergleichen(neu, self.soll)

    def test_anzahl_und_reihenfolge(self):
        for neu in [[], self.soll[:-1], self.soll + self.soll[:1], self.soll[1:] + self.soll[:1],
                    self.soll[:-1] + self.soll[:1], self.soll[::-1]]:
            with self.assertRaises(ValueError):
                vergleichen(neu, self.soll)

    def test_eindeutigkeit(self):
        with self.assertRaises(ValueError):
            eindeutig([("antwort", "a"), ("antwort", "a")])
        self.assertNotEqual(summe(zeilen(self.soll)), summe(zeilen(self.soll[::-1])))


if __name__ == "__main__":
    unittest.main()
