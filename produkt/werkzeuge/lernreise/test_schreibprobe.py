"""Offene Materialprobe zum Selberschreiben, keine fachliche Abnahme."""
import json
from pathlib import Path
import re
import unicodedata
import unittest


ROOT = Path(__file__).resolve().parents[2]
ORT = ROOT / "inhalte" / "lernreise"
LESEN = ROOT.parent / "steuerung" / "werkzeuge" / "lernreise"
DATEI = ORT / "schreibprobe-v1.json"


def laden(pfad):
    return json.loads(pfad.read_text(encoding="utf-8"))


def norm(text, art):
    text = unicodedata.normalize("NFC", text.strip())
    if art == "genau":
        return text
    if art == "zahl":
        return str(int(text)) if re.fullmatch("[0-9]{1,4}", text) else None
    return " ".join(re.sub(r"[.?!]$", "", text).split()).replace("’", "'").lower()


class SchreibprobeTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.alle = laden(DATEI)

    def test_auslieferung(self):
        quelle = ROOT / "Packages" / "Sources" / "TaskEngine" / "Schreibfragen.swift"
        teile = quelle.read_text(encoding="utf-8").split('"""')
        self.assertEqual(len(teile), 3)
        self.assertEqual(teile[1].strip(), DATEI.read_text(encoding="utf-8").strip())
        self.assertEqual(len(self.alle), 147)
        self.assertEqual(len({z["abschnitt"] for z in self.alle}), 147)
        self.assertEqual(len({z["frage"] for z in self.alle}), 147)
        self.assertEqual(sum(len(z["loesungen"]) for z in self.alle), 187)

    def test_keine_uebernahme(self):
        ursprung = laden(ORT / "antwortspuren-v1.json")
        wahl = laden(ORT / "formuebung-v1.json")
        for z, v, a in zip(self.alle, ursprung, wahl, strict=True):
            with self.subTest(z["abschnitt"]):
                self.assertEqual(z["abschnitt"], a["abschnitt"])
                self.assertEqual((z["abschnitt"], z["bezug"], z["art"]), (v["abschnitt"], v["frage"], v["art"]))
                self.assertNotIn(z["frage"], [v["frage"], a["frage"]])
                alt = v["passend"] + v["abweichend"] + v["weitere"] + list(v["erneut"]) + [a["passt"], a["anders"]]
                vorhanden = {norm(w, z["art"]) for w in alt}
                neu = {norm(w, z["art"]) for w in z["loesungen"]}
                self.assertGreater(len(neu), 0)
                self.assertNotIn(None, neu)
                self.assertEqual(len(neu), len(z["loesungen"]))
                self.assertTrue(neu.isdisjoint(vorhanden))

    def test_sprachform(self):
        for z in self.alle:
            self.assertEqual(set(z), {"abschnitt", "art", "bezug", "frage", "loesungen", "grund"})
            self.assertTrue(z["frage"].endswith("?") and 24 <= len(z["frage"]) <= 180)
            self.assertTrue(z["grund"].endswith(".") and 20 <= len(z["grund"]) <= 175)
            for wert in [z["frage"], z["grund"], *z["loesungen"]]:
                self.assertEqual(wert.strip(), wert)
                self.assertNotRegex(wert, r"ß|@|://|www\.|[<>\r\n\t]")
            for wert in z["loesungen"]:
                self.assertTrue(1 <= len(wert) <= 80)
                if z["art"] == "zahl":
                    self.assertRegex(wert, "^[0-9]{1,4}$")

    def test_gegenlesung_ohne_schluessel(self):
        fragen = laden(LESEN / "schreibprobe-fragen-v1.json")
        gelesen = laden(LESEN / "schreibprobe-antworten-v1.json")
        self.assertFalse(gelesen["unabhängigeFreigabe"])
        geaendert = []
        for i, (z, f, antwort) in enumerate(zip(self.alle, fragen, gelesen["antworten"], strict=True), 1):
            self.assertEqual(set(f), {"nr", "art", "frage"})
            self.assertEqual((i, z["art"]), (f["nr"], f["art"]))
            if z["frage"] != f["frage"]:
                geaendert.append(i)
            self.assertIn(norm(antwort, z["art"]), {norm(a, z["art"]) for a in z["loesungen"]})
        self.assertEqual(geaendert, gelesen["nachherGeändert"])


if __name__ == "__main__":
    unittest.main()
