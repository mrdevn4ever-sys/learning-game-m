import json
import unittest

import medienlabor as labor


class Laborprobe(unittest.TestCase):
    def setUp(self):
        self.a = json.loads(labor.QUELLE.read_bytes())
        self.stufen = json.loads(labor.STUFEN.read_bytes())["eintraege"]

    def test_quelle_und_app(self):
        self.assertEqual(labor.erzeugen().encode(), labor.ZIEL.read_bytes())

    def test_vergleich_der_offen_geloesten_fragen(self):
        # Die Vergleichsantworten stammen aus dem getrennten Durchgang
        # ohne sichtbare Auflösung. Verglichen wird der Wortlaut, kein Index.
        werte = {
            "MI.1.1.a": "Das Platschen des Froschs.",
            "MI.1.1.b": "Ich beobachte ihn vom Start bis zum Stillstand.",
            "MI.1.1.c": "Dachs kann sie weiterhin anderen zeigen.",
            "MI.1.2.b": "Ich bin ganz erschrocken.",
            "MI.1.3.a": "Ich zeichne oben einen Stiel und unten einen kleinen Zipfel.",
            "MI.1.3.c": "Die vordere Hälfte fährt schon im Tunnel, die hintere ist noch draussen.",
            "MI.1.4.a": "Hoi! Ich mag Gelb. Wo pflanzen wir sie?",
            "MI.1.4.b": "Je ein Rollenzeichen neben der Standidee.",
            "MI.1.4.c": "«Ich frage Biber zuerst, ob ich euch eine Kopie geben darf.»",
            "MI.2.1.c": "Kreis, Stern, Stern, Kreis",
            "MI.2.1.e": "Eine Präsentation",
            "MI.2.1.g": "Ein Fehler ist erkennbar. Gemeint ist rechts.",
            "MI.2.3.a": "Ich öffne «Stempel».",
            "MI.2.3.b": "Sie muss Feder und Blatt vertauschen.",
            "MI.2.3.d": "Stempel",
            "MI.2.3.e": "Das Puzzlespiel mit seiner Regel für passende Teile.",
            "MI.2.3.f": "Die ältere Fassung im Flashspeicher.",
            "MI.2.3.g": "Ich wähle «Alle Bücher» und suche den Titel erneut.",
            "MI.2.3.h": "Auf einer anderen Speicherkarte, die zu Hause blieb.",
            "MI.2.3.j": "Die Zeitung liegt im Internet. Nur die Redaktion kann sie öffnen.",
            "MI.2.3.k": "Die Karte mit 100 MB freiem Platz und 6 MB/s."
        }
        self.assertEqual({a["code"]: a["antworten"][a["richtig"]] for a in self.a}, werte)
        for a in self.a:
            self.assertNotEqual(a["antworten"][1 - a["richtig"]], werte[a["code"]])

    def test_falsche_auftraege(self):
        varianten = [
            {"richtig": 2}, {"richtig": False}, {"klasse": 6}, {"klasse": True},
            {"code": self.a[-1]["code"]}, {"titel": self.a[1]["titel"]},
            {"wechsel": self.a[0]["auftrag"]}, {"antworten": ["Kreis", "kreis"]},
            {"grenze": ""}, {"pruefen": " "}, {"beispiel": "https://example.org/"},
            {"frage": self.a[1]["frage"]}, {"zusatz": "x"},
        ]
        for ersatz in varianten:
            with self.subTest(ersatz=ersatz), self.assertRaises(ValueError):
                labor.prüfen([self.a[0] | ersatz] + self.a[1:], self.stufen)
        with self.assertRaises(ValueError):
            labor.prüfen(self.a[:-1], self.stufen)

    def test_kanton_zyklus_und_fundstelle(self):
        for ort in ("LU", "BE"):
            for ersatz in [{"url": "https://example.org"}, {"stufen1": []}, {"seiten": [10]}]:
                with self.subTest(ort=ort, ersatz=ersatz), self.assertRaises(ValueError):
                    labor.prüfen(self.a, [z | ersatz if z["kanton"] == ort and z["code"] == "MI.1.1"
                                          else z for z in self.stufen])


if __name__ == "__main__":
    unittest.main()
