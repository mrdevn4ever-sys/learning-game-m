import unittest
from unittest.mock import Mock

from freifragen import DATEI, FELDER, QUELLE, TEXTE, ZWEIT, laden, norm, prüfen, quelle


class FreifragenTest(unittest.TestCase):
    def setUp(self):
        self.daten = laden(QUELLE)
        self.blind = laden(ZWEIT)

    def test_abgleich(self):
        daten = prüfen(self.daten, self.blind)
        self.assertEqual(len(daten), 147)
        self.assertEqual(quelle(daten).encode(), DATEI.read_bytes())

    def test_alle_abschnitte_mit_einzeln_veraenderten_eintraegen(self):
        # Den Prüffall mit seiner Gegenprobe voranstellen. Der übrige Katalog
        # bleibt vollständig, der Validator kann beim ersten Fehler abbrechen.
        for i, (z, e) in enumerate(zip(self.daten, self.blind, strict=True)):
            rest = self.daten[:i] + self.daten[i + 1:]
            weitere = self.blind[:i] + self.blind[i + 1:]
            falsch = z["abweichend"][0]
            text = TEXTE[i % len(TEXTE)]
            fälle = [
                ("Lösung vertauscht", dict(z, passend=[falsch], abweichend=z["passend"]), e, "Zweitantwort"),
                ("Falsche Gegenprobe", z, dict(e, wahl=falsch), "Zweitantwort"),
                ("Fremder Auftrag", z, dict(e, frage=weitere[0]["frage"]), "Zweitantwort"),
                ("Fremdes Format", z, dict(e, format=e["format"] + " Neu"), "Zweitantwort"),
                ("Doppelte Variante", dict(z, abweichend=[falsch, falsch]), e, "Schlüssel"),
                ("Fremder Text", {**z, text: rest[0][text]}, e, text),
                ("Eingabeart", dict(z, art="auswahl"), e, "Eingabearten"),
                ("Gleiche Lösung und Abweichung", dict(z, abweichend=[z["passend"][0]]), e, "Schlüssel"),
            ]
            for feld in sorted(FELDER):
                ohne = {k: v for k, v in z.items() if k != feld}
                fälle.append(("Fehlendes Feld " + feld, ohne, e, "Lernseite|Eingabearten|" + feld))
            for fall, daten, antwort, grund in fälle:
                with self.subTest(abschnitt=z["abschnitt"], fall=fall):
                    with self.assertRaisesRegex(ValueError, grund):
                        prüfen([daten] + rest, [antwort] + weitere)

    def test_doppelte_json_schluessel_auch_bei_gleichem_wert(self):
        pfad = Mock()
        pfad.read_bytes.return_value = b'[{"wahl":"3","wahl":"3"}]'
        with self.assertRaisesRegex(ValueError, "Doppelter JSON-Schlüssel"):
            laden(pfad)

    def test_doppelte_varianten_nach_normalisierung(self):
        for art, links, rechts in [("zahl", "3", "003"), ("wort", "L’eau", "l'eau!"),
                                   ("genau", "Bäume", "Ba\u0308ume")]:
            with self.subTest(art=art):
                daten = self.daten.copy()
                i = next(i for i, z in enumerate(daten) if z["art"] == art)
                daten[i] = dict(daten[i], passend=[links], abweichend=[rechts])
                with self.assertRaisesRegex(ValueError, "Schlüssel"):
                    prüfen(daten, self.blind)

    def test_woerter_und_genaue_schreibweisen(self):
        self.assertEqual(norm("  Der   Kater!  ", "wort"), "der kater")
        self.assertEqual(norm("L’eau.", "wort"), "l'eau")
        self.assertNotEqual(norm("L’eau.", "genau"), "l'eau")
        self.assertNotEqual(norm("0101", "genau"), norm("101", "genau"))
        self.assertEqual(norm("0101", "zahl"), "101")
        self.assertNotEqual(norm("Bäume", "genau"), norm("bäume", "genau"))

    def test_ungueltige_zahlen(self):
        for s in ("", "-1", "1+", "1.0", "3,0", "02 cm", "00001", "²", "３", "1 0"):
            with self.subTest(wert=s), self.assertRaises(ValueError):
                norm(s, "zahl")

    def test_keine_fremden_lernseiten_oder_zusatzfelder(self):
        for wechsel in (dict(basis="C"), dict(abschnitt="unbekannt"), dict(antwort="A")):
            with self.subTest(wechsel=wechsel), self.assertRaisesRegex(ValueError, "Lernseite"):
                prüfen([{**self.daten[0], **wechsel}] + self.daten[1:], self.blind)

    def test_keine_verkuerzten_kataloge(self):
        for daten, blind in [(self.daten[1:], self.blind), (self.daten, self.blind[1:])]:
            with self.assertRaisesRegex(ValueError, "147 Einträge"):
                prüfen(daten, blind)
