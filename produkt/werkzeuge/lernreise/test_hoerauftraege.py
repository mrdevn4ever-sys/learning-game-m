"""Alle Hörbeispiele gegen die Lernseiten und die zugehörigen Fragen prüfen."""
import unittest
from pathlib import Path
from collections import Counter


PRODUKT = Path(__file__).resolve().parents[2]
KATALOG = PRODUKT / "Packages/Sources/TaskEngine"


def lese(name):
    for zeile in (KATALOG / (name + ".swift")).read_text(encoding="utf-8").splitlines():
        if zeile.strip().startswith(("englisch-", "franzoesisch-")):
            yield zeile.strip().split("|")


class Hoerauftraege(unittest.TestCase):
    def test_auftraege_und_aufloesungen(self):
        lektionen = {z[0] for name in ("LerntexteSprachen", "LerntexteZusatzSprache") for z in lese(name)}
        alle = list(lese("Sprachbeispiel"))
        self.assertEqual(len(alle), 48)
        self.assertEqual({z[0] for z in alle}, lektionen)
        self.assertEqual(Counter(tuple(z[0].split("-")[:2]) for z in alle),
                         {(s, str(k)): 6 for s in ("englisch", "franzoesisch") for k in range(3, 7)})
        for i in range(5):
            self.assertEqual(len({z[i] for z in alle}), 48)
        for fach, original, deutsch, frage, tipp in alle:
            with self.subTest(kennung=fach):
                self.assertTrue(frage.endswith("?") and tipp.endswith("."))
                self.assertNotEqual(deutsch, original)
                for text in (frage, tipp):
                    self.assertTrue(18 <= len(text) <= 140)
                    self.assertNotIn(deutsch, text)
                    self.assertNotIn(original, text)

    def test_farbwechsel_und_zahlwoerter(self):
        seiten = {z[0]: z[3:5] for z in lese("LerntexteSprachen")}
        sätze = {z[0]: z[1:] for z in lese("Sprachbeispiel")}
        for nr, beispiel, paare, objekte in [
            ("englisch-3-farbe-v1", ["A red ball", "A blue bag"],
             [("yellow bus", "gelber Bus"), ("red ball", "roter Ball")], ("Bus", "Ball")),
            ("franzoesisch-5-menge-v1", ["«Six» heisst sechs", "«seize» sechzehn", "«dix-sept» siebzehn"],
             [("seize livres", "sechzehn Bücher"), ("six sacs", "sechs Taschen"),
              ("dix-sept crayons", "siebzehn Stifte")], ("Bücher", "Taschen", "Stifte"))]:
            original, deutsch, frage, tipp = sätze[nr]
            for teil in beispiel:
                self.assertIn(teil, " ".join(seiten[nr]))
            for a, b in paare:
                self.assertIn(a, original)
                self.assertIn(b, deutsch)
                for wort in (a.split()[0], b.split()[0]):
                    self.assertNotIn(wort, (frage + " " + tipp).lower().split())
            self.assertTrue(all(w in frage for w in objekte))

    def test_frage_und_tipp_ohne_aufloesung(self):
        view = (PRODUKT / "App/Chnobel/Views/LernmaterialView.swift").read_text(encoding="utf-8")
        teil = view.split("private struct Hörauftrag: View {", 1)[1].split("\n}", 1)[0]
        self.assertIn("@State private var offen = false", teil)
        self.assertIn("if offen {\n                Text(satz.hinweis)", teil)
        self.assertIn('ton.deutsch("Frage hören", satz.auftrag,', teil)
        self.assertIn('ton.deutsch("Hörtipp hören", satz.hinweis,', teil)
        self.assertIn("if phase != .active { offen = false", teil)
        self.assertIn("ton.stoppen()", teil)
        for fremd in ("satz.original", "satz.deutsch", "speichern(", "journal."):
            self.assertNotIn(fremd, teil)
        self.assertIn('DisclosureGroup("Mitlesen")', view)
        self.assertIn('DisclosureGroup("Auf Deutsch")', view)
