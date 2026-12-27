"""Gegenproben zum Vergleich der offenen Antwortreihen."""
import copy
import json
import unittest
import zielvergleich as v


class Vergleich(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.inhalt = v.z.prüfen(v.z.laden())
        cls.daten = json.loads((v.HERE / "zielwege-vergleich.json").read_text(), object_pairs_hook=v.z.eindeutig)

    def test_originale_beide_konflikte_bleiben_nachvollziehbar(self):
        ergebnis = v.abgleich(self.inhalt, self.daten)
        self.assertEqual(ergebnis["eins"], {"sport-2-signal-v1:2"})
        self.assertEqual(ergebnis["zwei"], {"informatik-3-schleife-v1:4"})

    def test_geaenderte_antworten_oder_fehlende_durchgaenge(self):
        for nr in range(9):
            with self.subTest(nr=nr):
                stoff = copy.deepcopy(self.inhalt)
                daten = copy.deepcopy(self.daten)
                if nr == 0:
                    del daten["eins"][stoff[0]["id"]]
                if nr == 1:
                    daten["eins"]["sport-2-signal-v1"] = "1111"
                if nr == 2:
                    daten["zwei"]["informatik-3-schleife-v1"] = "0000"
                if nr == 3:
                    daten["drei"].pop("informatik-3-schleife-v1:4")
                if nr == 4:
                    daten["vier"]["sport-6-vertiefung-folge-v1:2"][0] = "Ab sechs"
                if nr == 5:
                    daten["korrekturen"].pop("nmg-1-sinn-v1:2")
                if nr == 6:
                    f = stoff[0]["fragen"][0]
                    f[1], f[2] = f[2], f[1]
                if nr == 7:
                    daten["drei"]["nmg-1-sinn-v1:2"][1] = ""
                if nr == 8:
                    daten["drei"]["fremd:1"] = ["0", "Nicht im Katalog."]
                with self.assertRaises(ValueError):
                    v.abgleich(stoff, daten)


if __name__ == "__main__":
    unittest.main()
