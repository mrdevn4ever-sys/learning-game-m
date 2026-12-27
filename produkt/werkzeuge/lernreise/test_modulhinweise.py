import unittest
from modulhinweise import DATEI, laden, prüfen, quelle


class ModulhinweiseTest(unittest.TestCase):
    def setUp(self):
        self.daten = laden()

    def test_abgleich(self):
        self.assertEqual(quelle(prüfen(self.daten)), DATEI.read_text())

    def test_jede_zuordnung(self):
        for aufgabe in self.daten:
            for weg in aufgabe["wege"]:
                with self.subTest(aufgabe=aufgabe["id"], text=weg["wahl"]):
                    vorher = weg["wahl"]
                    weg["wahl"] = "Fremde Antwort"
                    with self.assertRaisesRegex(ValueError, "Zuordnung"):
                        prüfen(self.daten)
                    weg["wahl"] = vorher

    def test_anderer_auftrag(self):
        self.daten[6]["frage"] += " Anderer Fall."
        with self.assertRaisesRegex(ValueError, "Frage"):
            prüfen(self.daten)

    def test_wiederholung(self):
        w = self.daten[4]["wege"]
        w[0]["text"] = w[1]["text"]
        with self.assertRaisesRegex(ValueError, "Hinweis"):
            prüfen(self.daten)

    def test_fehlende_zeile(self):
        self.daten[1]["wege"].pop()
        with self.assertRaisesRegex(ValueError, "Anzahl"):
            prüfen(self.daten)

    def test_doppelte_kennung(self):
        self.daten[-1] = self.daten[0]
        with self.assertRaisesRegex(ValueError, "Kennungen"):
            prüfen(self.daten)
