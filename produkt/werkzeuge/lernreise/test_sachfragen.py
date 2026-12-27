import unittest
import sachfragen as s


class SachfragenTests(unittest.TestCase):
    def test_alle_acht_je_klasse_und_eingebetteter_stand(self):
        z = s.prüfen(s.laden(s.QUELLE), s.laden(s.ZWEIT))
        self.assertEqual([len([q for q in z if q["klasse"] == k]) for k in range(1, 7)], [8] * 6)
        self.assertEqual(s.quelle(z), s.DATEI.read_text())

    def test_jede_abweichende_antwort_wird_erkannt(self):
        z = s.laden(s.QUELLE)
        for i in range(48):
            with self.subTest(i=i):
                neu = s.laden(s.ZWEIT)
                neu[i]["soll"] += 1
                with self.assertRaises(ValueError):
                    s.prüfen(z, neu)

    def test_rollen_einheiten_und_transfer(self):
        for feld in ("vertauscht", "falsche Einheit", "anderes Modell", "Zahl", "keine Frage",
                     "doppelter Hinweis", "Platzhalter", "Einspruch", "verraten"):
            with self.subTest(feld=feld):
                z, neu = s.laden(s.QUELLE), s.laden(s.ZWEIT)
                if feld == "vertauscht":
                    z[3]["a"], z[3]["b"] = z[3]["b"], z[3]["a"]
                if feld == "falsche Einheit":
                    neu[0]["einheit"] = "Murmeln"
                if feld == "anderes Modell":
                    neu[1]["modell"] = "offen"
                if feld == "Zahl":
                    z[1]["frage"] += " 3"
                if feld == "keine Frage":
                    z.pop()
                if feld == "doppelter Hinweis":
                    z[3]["hinweis"] = z[4]["hinweis"]
                if feld == "Platzhalter":
                    z[4]["probe"] = ""
                if feld == "Einspruch":
                    neu[-1]["einwand"] = "unklar"
                if feld == "verraten":
                    z[0]["hinweis"] += " Es sind 9."
                with self.assertRaises(ValueError):
                    s.prüfen(z, neu)
