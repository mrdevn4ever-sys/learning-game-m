import json
import unittest

from swifttexte import (
    Parser, SPRACHE, REGEL, ausgabe, baum, eindeutig, git, stellen,
)


class TestSwifttexte(unittest.TestCase):
    def setUp(self):
        self.parser = Parser(SPRACHE)

    def texte(self, text):
        return [x[-1] for x in stellen(text.encode(), self.parser)]

    def test_wiederholung_ist_eine_neue_stelle(self):
        quelle = 'let ü = ["Üben", "Üben"]'.encode()
        a, b = stellen(quelle, self.parser)
        self.assertEqual(a[-1], b[-1])
        self.assertEqual(a[1], quelle.index(b'"'))
        self.assertEqual(a[1]+1, a[4])
        self.assertLess(a[1], b[1])
        self.assertEqual(quelle[b[1]:b[2]].decode(), '"Üben"')

    def test_keine_kommentare(self):
        text = '/* Text("Nein") */\nlet a = "" // "Kommentar"\n'
        self.assertEqual(self.texte(text), ['""'])

    def test_roh_mehrzeilig_und_escape(self):
        roh = '#"Ein "Wort" im Text"#'
        mehr = '"""\nErste Zeile\nZweite Zeile\n"""'
        buch = r'"Das \"Buch\""'
        text = f'let a = {roh}\nlet b = {mehr}\nlet c = {buch}\n'
        self.assertEqual(self.texte(text), [roh, mehr, buch])

    def test_interpolation_mit_verschachtelten_ausdruecken(self):
        wort = r'"Noch \(bereit ? "eins" : "zwei")"'
        self.assertEqual(self.texte("let a = " + wort), [wort, '"eins"', '"zwei"'])

    def test_unvollstaendiges_literal_stoppt(self):
        with self.assertRaises(ValueError):
            self.texte('let a = "offen')

    def test_unvollstaendige_kennung_stoppt(self):
        with self.assertRaises(ValueError):
            baum("HEAD")

    def test_nur_offene_eintraege_am_echten_stand(self):
        stand = git("rev-parse", "HEAD").decode().strip()
        index = baum(stand)
        self.assertFalse(any("/Tests/" in p or "ChnobelUITests" in p for p in index))
        regel = json.loads(git("cat-file", "blob", index[REGEL]), object_pairs_hook=eindeutig)
        zeit = git("show", "-s", "--format=%cI", stand).decode().strip()
        pfad = "produkt/App/Chnobel/Views/WortkartenView.swift"
        quelle = git("cat-file", "blob", index[pfad])
        belege = [json.loads(d) for _, d in ausgabe(pfad, quelle, self.parser, stand, zeit, regel)]
        self.assertIn('"In einem neuen Satz üben"', [b["claim"] for b in belege])
        self.assertIn('"nachversuch-luecke"', [b["claim"] for b in belege])
        self.assertEqual(len(belege), len({b["geltungsbereich"]["ziel"] for b in belege}))
        for b in belege:
            self.assertEqual(b["ergebnis"], "open")
            self.assertEqual(b["verfahren"], "none")
            self.assertEqual(b["geltungsbereich"]["kandidat"], stand)
            z = b["geltungsbereich"]["ziel"]
            self.assertTrue(z.startswith(pfad+"#L"))
            i, j = map(int, z.rsplit("-", 2)[1:])
            self.assertEqual(quelle[i:j].decode(), b["claim"])


if __name__ == "__main__":
    unittest.main()
