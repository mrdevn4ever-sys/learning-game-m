"""Die zusätzlich ausgewiesenen Kapitelverweise müssen reproduzierbar sein."""
from copy import deepcopy
import re
import unittest

from kapitel import AUFGABEN, ZIEL, SEITE, herstellen
from lernziele import lesen


class KapitelTest(unittest.TestCase):
    def setUp(self):
        self.quelle = lesen("primarstufe/kapitel")
        self.index = {e["id"]: e for e in self.quelle["aufgaben"]}

    def test_fragehilfen_gehoeren_zum_eigenen_auftrag(self):
        # Unabhängige Merkmale der Situationen, je Fach in aufsteigender Klasse.
        merkmale = {
            "mathematik": ["roten Kreise", "Stäbchen", "sechs leere Kreise", "598 und 603",
                           "gleich langen Streifen", "geordneten Reihe"],
            "deutsch": ["Haus ganz langsam", "beide Mützen", "bei der Bank", "Miras Schuhe",
                        "Tagebuch", "den Hof"],
            "englisch": ["ersten Gegenstand", "Bestellung", "gesperrte Brücke", "geänderte Abfahrt"],
            "franzoesisch": ["Figur für Lou", "den Äpfeln", "Kinderzahl", "Zeit und Ort"],
            "nmg": ["die Ente", "Eiswürfel", "Fuss des Stabs", "jeden Topf", "westlich", "drei Tage"],
            "informatik": ["zwei Pfeilen", "Waage", "einzige Runde", "Pluszeichen", "zehn Punkte",
                           "ganze Schule"],
            "musik": ["Finger länger", "Lautstärke", "Handbewegung", "vierten", "ersten Ruf", "Puls beider"],
            "gestalten": ["Windstoss", "Schnur", "vorderen Bildteils", "Erkennungszeichen", "Bühne", "Plakat"],
            "technik": ["gefaltete Blatt", "Umdrehen", "zum ersten Mal zwei Streifen nacheinander", "linke Rad",
                        "Musterrichtung", "Belastungen"],
            "sport": ["um den Stein", "Signal wandert", "Wechselzone", "Passlinien", "von A nach B", "ersten Pass"],
            "bne": ["keine Rolle", "Lesegruppe", "den Apfel", "Weg des Gastes", "zehn Kinder", "kleineren Gruppe"],
        }
        soll = {f"{fach}-{i}-praxis-v1": wort for fach, liste in merkmale.items()
                for i, wort in enumerate(liste, start=7 - len(liste))}
        soll.update({"mathematik-1-zug-v1": "zweiten Wagen", "mathematik-5-garten-v1": "Zaun"})
        original = AUFGABEN.read_text(encoding="utf-8")
        namen = dict(re.findall(r'Transferaufgabe\(id: "([^"]+)", fach: \.\w+, stufe: \d,\s+titel: "([^"]+)"', original))
        text = ZIEL.with_name("Kapitelschritt.swift").read_text(encoding="utf-8")
        zeilen = re.findall(r'case \("([^"]+)", "([^"]+)"\):\s+"([^"]+)"', text)
        self.assertEqual(len(zeilen), 64)
        self.assertEqual({nr for nr, _, _ in zeilen}, set(namen))
        self.assertEqual(namen.keys(), soll.keys())
        self.assertEqual(len({tipp for _, _, tipp in zeilen}), 64)
        for nr, titel, frage in zeilen:
            with self.subTest(kennung=nr):
                self.assertEqual(namen[nr], titel)
                self.assertIn("?", frage)
                self.assertIn(soll[nr], frage)
                self.assertNotIn(frage, original)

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
