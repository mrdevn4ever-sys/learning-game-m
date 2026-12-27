import unittest
from modultransfer import QUELLE, ZWEIT, DATEI, laden, prüfen, quelle


class ModultransferTest(unittest.TestCase):
    def setUp(self):
        self.daten = laden(QUELLE)
        self.zweit = laden(ZWEIT)

    def test_abgleich(self):
        self.assertEqual(quelle(prüfen(self.daten, self.zweit)), DATEI.read_text())

    def test_alle_vertauschten_loesungen(self):
        for k in self.daten:
            with self.subTest(abschnitt=k["abschnitt"]):
                k["richtig"], k["falsch2"] = k["falsch2"], k["richtig"]
                with self.assertRaisesRegex(ValueError, "Zweitantwort"):
                    prüfen(self.daten, self.zweit)
                k["richtig"], k["falsch2"] = k["falsch2"], k["richtig"]

    def test_fremde_basis(self):
        self.daten[7]["basis"] = "C"
        with self.assertRaisesRegex(ValueError, "Verknüpfung"):
            prüfen(self.daten, self.zweit)

    def test_gleicher_hinweis(self):
        self.daten[1]["hinweis2"] = self.daten[1]["hinweis1"]
        with self.assertRaisesRegex(ValueError, "wiederverwendet"):
            prüfen(self.daten, self.zweit)

    def test_doppelte_frage(self):
        self.daten[6]["frage"] = self.daten[4]["frage"]
        with self.assertRaisesRegex(ValueError, "doppelt"):
            prüfen(self.daten, self.zweit)

    def test_fehlender_abschnitt(self):
        self.daten.pop()
        with self.assertRaisesRegex(ValueError, "Umfang"):
            prüfen(self.daten, self.zweit)

    def test_andere_wahlmoeglichkeit(self):
        self.zweit[35]["antworten"][1] += " neu"
        with self.assertRaisesRegex(ValueError, "Zweitantwort"):
            prüfen(self.daten, self.zweit)
