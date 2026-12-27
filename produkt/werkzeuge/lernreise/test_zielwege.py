import copy
import unittest
import zielwege as z


class ZielwegePrüfung(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.daten = z.laden()

    def test_eingebetteter_katalog(self):
        zweige = z.prüfen(self.daten)
        self.assertEqual(len(zweige), 147)
        self.assertEqual(z.DATEI.read_text(), z.quelle(zweige))

    def test_verkuerzt_oder_vertauscht(self):
        for feld in ("fehlt", "fremd", "falscherBereich", "doppelt", "ohneTransfer"):
            with self.subTest(feld=feld):
                neu = copy.deepcopy(self.daten)
                a = neu["Welt"]
                if feld == "fehlt":
                    a.pop()
                if feld == "fremd":
                    a[0]["id"] += "-falsch"
                if feld == "falscherBereich":
                    a[0], neu["Praxis"][0] = neu["Praxis"][0], a[0]
                if feld == "doppelt":
                    a[1] = a[0]
                if feld == "ohneTransfer":
                    a[0]["fragen"].pop()
                with self.assertRaises(ValueError):
                    z.prüfen(neu)

    def test_keine_testfrage_und_keine_leere_hilfe(self):
        for feld in ("testfrage", "doppelt", "gleich", "verrat", "ohneHilfe", "ohneVoraussetzung",
                     "keineAndereDarstellung", "falschesSchema"):
            with self.subTest(feld=feld):
                neu = copy.deepcopy(self.daten)
                a = neu["SpracheZahl"][0]
                f = a["fragen"][0]
                if feld == "testfrage":
                    f[0] = min(z.sammle()[1])
                if feld == "doppelt":
                    f[0] = a["fragen"][2][0]
                if feld == "gleich":
                    f[1] = f[2]
                if feld == "verrat":
                    f[3] = f[1]
                if feld == "ohneHilfe":
                    f[4] = " "
                if feld == "ohneVoraussetzung":
                    a["vorwissen"] = ""
                if feld == "keineAndereDarstellung":
                    a["darstellung"] = a["vorwissen"]
                if feld == "falschesSchema":
                    a["extra"] = "offen"
                with self.assertRaises(ValueError):
                    z.prüfen(neu)


if __name__ == "__main__":
    unittest.main()
