"""Offene Tests der Bereichsgrenzen und Zuordnungen. Keine Freigabe."""
from copy import deepcopy
import json
from pathlib import Path
import sys
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parent))
import spannen as s


class SpannenTests(unittest.TestCase):
    def pruefe(self, a, b, grenzen):
        self.assertEqual(s.blöcke(a, b), grenzen)
        s.rekonstruieren(a, b, s.teile(a, b))

    def test_bytes_statt_zeichen_mit_crlf(self):
        self.pruefe("Öl\r\nbär\n".encode(), "Öl\r\nbäl\n".encode(), [(8, 9, 8, 9)])
        self.pruefe(b"a\r\nb", b"a\nb", [(1, 2, 1, 1)])

    def test_letzte_zeile(self):
        self.pruefe(b"A\n", b"A", [(1, 2, 1, 1)])
        self.pruefe(b"A", b"A\n", [(1, 1, 1, 2)])
        self.pruefe(b"x\n", b"z\nx\n", [(0, 0, 0, 2)])

    def test_getrennte_aenderungen(self):
        self.pruefe(b"1\nmitte\n2", b"abc\nmitte\nxyz", [(0, 1, 0, 3), (8, 9, 10, 13)])

    def test_binaer_und_leer(self):
        self.pruefe(b"p\0a", b"p\0b", [(0, 3, 0, 3)])
        self.pruefe(b"abc", b"", [(0, 3, 0, 0)])
        self.pruefe(b"", b"", [])
        self.pruefe(b"gleich", b"gleich", [])

    def test_viele_gleiche_zeilen(self):
        mitte = b"e\n" * 350
        self.pruefe(b"a\n" + mitte + b"b", b"x\n" + mitte + b"y",
                    [(0, 1, 0, 1), (702, 703, 702, 703)])

    def test_luecke_tausch_und_doppelung(self):
        a, b = b"A\nB\nC", b"1\nB\n2"
        l = s.teile(a, b)
        for falsch in (l[1:], l[:-1], l[::-1], l+l, l[:1]*2, []):
            with self.assertRaises(ValueError):
                s.rekonstruieren(a, b, falsch)

    def test_grenzen_hashes_und_typen(self):
        a, b = b"alt", b"neu"
        l = s.teile(a, b)
        for k, v in (("vor", [0, 4]), ("nach", [1, 0]), ("vor", [-1, 3]),
                     ("vor", [False, 3]), ("nach", [0, 3.0]), ("vorSha256", "0"*64),
                     ("nachSha256", "0"*64), ("zusatz", True)):
            with self.assertRaises(ValueError):
                s.rekonstruieren(a, b, [l[0] | {k: v}])

    def test_unveraenderte_raender_nicht_mitzaehlen(self):
        a, b = b"abc", b"axc"
        ganz = dict(vor=[0, 3], nach=[0, 3], vorSha256=s.p.digest(a), nachSha256=s.p.digest(b))
        with self.assertRaisesRegex(ValueError, "Aufteilung"):
            s.rekonstruieren(a, b, [ganz])

    def test_fehlende_und_leere_datei_unterscheiden(self):
        leer = s.e.git_id("blob", b"")
        neu = s.index({}, {"app/a": ("100644", leer)}, {leer: b""}, ["app"])
        self.assertIsNone(neu[0]["vor"])
        self.assertEqual(neu[0]["nach"]["bytes"], 0)
        self.assertEqual(neu[0]["bereiche"], [])
        self.assertEqual(s.zusammenfassung(neu, ["app"])["app"]["neu"], 1)
        with self.assertRaises(ValueError):
            s.datei(None, b"mehr")

    def test_nicht_zugesicherter_inhalt_und_loeschung(self):
        blob = s.e.git_id("blob", b"a")
        alt = {"x": ("100644", blob)}
        with self.assertRaises(ValueError):
            s.index({}, alt, {blob: b"b"}, [])
        with self.assertRaises(ValueError):
            s.index(alt, {}, {}, [])

    def test_pfadgrenzen_reihenfolge_und_modus(self):
        blob = s.e.git_id("blob", b"x")
        vor = {"abc/a": ("100644", blob)}
        nach = {"abcd/a": ("100644", blob), "abc/a": ("100755", blob)}
        l = s.index(vor, nach, {blob: b"x"}, ["abc"])
        self.assertEqual([i["pfad"] for i in l], ["abc/a", "abcd/a"])
        self.assertEqual([i["wurzel"] for i in l], ["abc", "ausserhalb"])
        self.assertEqual(l[0]["bereiche"], [])
        self.assertNotEqual(l[0]["vor"]["modus"], l[0]["nach"]["modus"])
        with self.assertRaises(ValueError):
            s.gruppe("a/b/c", ["a", "a/b"])

    def test_abweichende_zuordnung(self):
        fest = dict(stand="b"*40, pfad="a", bereiche=s.teile(b"a", b"b"), uploadAuthorized=False)
        s.abgleich(fest, deepcopy(fest))
        for k, v in (("stand", "a"*40), ("pfad", "b"), ("bereiche", []), ("uploadAuthorized", 0)):
            with self.assertRaises(ValueError):
                s.abgleich(fest, fest | {k: v})
        with self.assertRaises(ValueError):
            json.loads('{"a":{"b":1,"b":1}}', object_pairs_hook=s.e.eindeutig)

    def test_git_namen_und_steuerzeichen(self):
        with patch.object(s.p, "git", return_value=b"M\0x y\0A\0a\0"):
            self.assertEqual(s.gitpfade("b"*40), [("a", "A"), ("x y", "M")])
        for daten in (b"M\0pfad", b"M\0pfad\0A\0"):
            with patch.object(s.p, "git", return_value=daten), self.assertRaises(ValueError):
                s.gitpfade("b"*40)


if __name__ == "__main__":
    unittest.main()
