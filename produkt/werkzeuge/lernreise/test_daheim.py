import unittest

import daheim as d


class DaheimTests(unittest.TestCase):
    def test_alle_ziele_eingebettet(self):
        ziele = d.prüfen(d.laden())
        self.assertEqual(len(ziele), 147)
        self.assertEqual(d.quelle(ziele), d.DATEI.read_text())

    def test_keine_luecken_oder_verwechslungen(self):
        for fehler in ("fehlt", "doppelt", "fremd", "reihenfolge", "name"):
            with self.subTest(fehler=fehler):
                z = d.laden()
                if fehler == "fehlt":
                    z.pop()
                if fehler == "doppelt":
                    z[1] = z[0]
                if fehler == "fremd":
                    z[2]["id"] = "unbekannt"
                if fehler == "reihenfolge":
                    z[1], z[2] = z[2], z[1]
                if fehler == "name":
                    z[0]["name"] = "Kind"
                with self.assertRaises(ValueError):
                    d.prüfen(z)

    def test_eigene_texte_und_eine_frage(self):
        for feld in ("idee", "beobachten"):
            for wert in (None, "", "zu kurz?", "kein Fragezeichen" * 16, "x" * 50 + "\x00?",
                         "A" * 50 + '"""#?', "doppelt", "kopie", "falscher Abschluss"):
                with self.subTest(feld=feld, wert=wert):
                    z = d.laden()
                    if wert == "doppelt":
                        wert = z[1][feld].upper()
                    if wert == "kopie":
                        wert = d.zielwege.laden()["SpracheZahl"][0]["fragen"][0][0]
                    if wert == "falscher Abschluss":
                        wert = z[0][feld].rstrip("?!.") + ("," if feld == "idee" else ".")
                    z[0][feld] = wert
                    with self.assertRaises(ValueError):
                        d.prüfen(z)
