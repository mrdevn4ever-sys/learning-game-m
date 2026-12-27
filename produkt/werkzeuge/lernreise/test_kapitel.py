"""Die zusätzlich ausgewiesenen Kapitelverweise müssen reproduzierbar sein."""
from copy import deepcopy
import unittest

from kapitel import ZIEL, SEITE, herstellen
from lernziele import lesen


class KapitelTest(unittest.TestCase):
    def setUp(self):
        self.quelle = lesen("primarstufe/kapitel")
        self.index = {e["id"]: e for e in self.quelle["aufgaben"]}

    def test_auslieferung_und_verweise(self):
        swift, seite = herstellen(self.quelle)
        self.assertEqual(swift.encode(), ZIEL.read_bytes())
        self.assertEqual(seite.encode(), SEITE.read_bytes())
        for ort in ("lu", "be"):
            self.assertEqual(seite.count("https://" + ort + ".lehrplan.ch/"), 56)
        self.assertEqual(seite.count(" · Rückgriff"), 2)
        self.assertEqual(seite.count(" · Vorgriff"), 4)

    def test_doppelter_oder_fehlender_auftrag_und_veralteter_text(self):
        for mutiert in [self.quelle["aufgaben"][:-1], self.quelle["aufgaben"] + self.quelle["aufgaben"][:1]]:
            with self.assertRaisesRegex(ValueError, "doppelte Anwendung"):
                herstellen(dict(self.quelle, aufgaben=mutiert))
        with self.assertRaisesRegex(ValueError, "Aufgabentext"):
            herstellen(dict(self.quelle, sha256="0" * 64))

    def test_fach_und_sprachenfolge(self):
        for id_, feld, wert in [
            ("englisch-3-praxis-v1", "BE", "FS2E.3.B.1.a"),
            ("franzoesisch-4-praxis-v1", "LU", "FS2F.3.A.1.c"),
            ("englisch-5-praxis-v1", "BE", "FS1E.3.B.1.c"),
            ("deutsch-1-praxis-v1", "LU", "BS.4.B.1.4c"),
            ("sport-6-praxis-v1", "BE", "BS.4.B.1.4e"),
            ("gestalten-2-praxis-v1", "BE", None),
            ("technik-1-praxis-v1", "BE", "TTG.2.A.1.99x"),
        ]:
            mit_fehler = deepcopy(self.quelle)
            eintrag = next(r for r in mit_fehler["aufgaben"] if r["id"] == id_)
            eintrag[feld] = wert
            with self.subTest(id=id_), self.assertRaisesRegex(ValueError, "Stufe|Sprachenfolge"):
                herstellen(mit_fehler)

    def test_keine_automatische_freigabe_oder_leere_grenze(self):
        with self.assertRaisesRegex(ValueError, "Quellenstand"):
            herstellen(dict(self.quelle, fachlichFreigegeben=True))
        self.index["nmg-3-praxis-v1"]["grenze"] = " "
        with self.assertRaisesRegex(ValueError, "Aussage"):
            herstellen(self.quelle)
