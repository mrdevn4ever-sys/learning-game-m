import unittest
from jahresaufgaben import QUELLE, ZWEIT, DATEI, laden, prüfen, quelle


class JahresaufgabenTest(unittest.TestCase):
    def setUp(self):
        self.daten = laden(QUELLE)
        self.zweit = laden(ZWEIT)

    def test_abgleich(self):
        self.assertEqual(quelle(prüfen(self.daten, self.zweit)), DATEI.read_text())

    def test_alle_schluessel(self):
        for k in self.daten:
            with self.subTest(bezug=k["bezug"]):
                k["richtig"] = 1 - k["richtig"]
                with self.assertRaisesRegex(ValueError, "Zweitantwort"):
                    prüfen(self.daten, self.zweit)
                k["richtig"] = 1 - k["richtig"]

    def test_antworttausch(self):
        self.daten[3]["antworten"].reverse()
        with self.assertRaisesRegex(ValueError, "Zweitantwort"):
            prüfen(self.daten, self.zweit)

    def test_fehler_in_zuordnung(self):
        self.daten[3]["bezug"] = self.daten[4]["bezug"]
        with self.assertRaisesRegex(ValueError, "Umfang"):
            prüfen(self.daten, self.zweit)

    def test_keine_wiederholung_der_hauptfrage(self):
        self.daten[2]["wechsel"] = self.daten[2]["auftrag"][:185]
        self.daten[2]["auftrag"] = self.daten[2]["wechsel"]
        with self.assertRaisesRegex(ValueError, "gleiche Darstellung"):
            prüfen(self.daten, self.zweit)

    def test_lesefassung(self):
        a = next(k for k in self.daten if k["bezug"].startswith("englisch"))
        a["auftrag"] = a["auftrag"].split("» ")[1]
        with self.assertRaisesRegex(ValueError, "Hörtext"):
            prüfen(self.daten, self.zweit)
