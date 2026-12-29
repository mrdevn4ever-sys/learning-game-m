"""Manipulierte Messungen dürfen keine passende Zeile vortäuschen."""
import unittest
from eingaben import anfragen, kontrolle, zeile


class Lesetest(unittest.TestCase):
    def setUp(self):
        self.soll = [("mathe", "MA.1", "Ausdruck", "passt", False),
                     ("sprachen", "FS", "Beide", "offen", False),
                     ("heft", "kurz", "Mi.", "passt", True)]
        self.werte = [
            dict(nr=i, urteil=u, schreibvergleich=t, eingabehilfe=(u == "offen"))
            for i, (_, _, _, u, t) in enumerate(self.soll, 1)
        ]

    def roh(self):
        return "".join(zeile(x) + "\n" for x in self.werte).encode()

    def test_anfragen_ohne_ergebnis(self):
        self.assertNotIn(b"passt", anfragen(self.soll))
        self.assertNotIn(b"offen", anfragen(self.soll))
        self.assertEqual(kontrolle(self.soll, self.roh(), True)["zähler"]["anderesUrteil"], 0)

    def test_zusatz_oder_auslassung(self):
        for x in [self.roh() + b"{}\n", self.roh().splitlines()[0], b""]:
            with self.assertRaises(ValueError):
                kontrolle(self.soll, x, True)

    def test_eingabe_und_felder(self):
        for nr, name, falsch in [(0, "nr", True), (1, "urteil", "passt"), (1, "eingabehilfe", False),
                                 (0, "eingabehilfe", True), (0, "urteil", "weicht"),
                                 (0, "schreibvergleich", 0), (2, "schreibvergleich", False)]:
            with self.subTest(feld=name), self.assertRaises(ValueError):
                roh = self.roh().splitlines()
                roh[nr] = zeile({**self.werte[nr], name: falsch}).encode()
                kontrolle(self.soll, b"\n".join(roh), True)

    def test_fruehere_abweichung_getrennt_ausweisen(self):
        self.werte[1]["eingabehilfe"] = False
        self.werte[0]["urteil"] = "offen"
        self.werte[2]["schreibvergleich"] = False
        alt = kontrolle(self.soll, self.roh(), False)
        self.assertEqual(alt["zähler"]["anderesUrteil"], 1)
        self.assertEqual(alt["zähler"]["andereSchreibmeldung"], 1)
        self.assertEqual(alt["sollIst"]["mathe"]["passt/offen"], 1)
