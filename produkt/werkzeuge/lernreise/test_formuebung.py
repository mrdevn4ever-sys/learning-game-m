"""Abgleich der 147 Formübungen mit Auftrag und bisherigen Kurzantworten."""

import json
from pathlib import Path
import re
import unicodedata
import unittest


ROOT = Path(__file__).resolve().parents[2]
INHALT = ROOT / "inhalte" / "lernreise"
QUELLE = ROOT / "Packages" / "Sources" / "TaskEngine" / "Formbeispiele.swift"


def laden(name):
    return json.loads((INHALT / (name + "-v1.json")).read_text(encoding="utf-8"))


def norm(text, art):
    text = unicodedata.normalize("NFC", text.strip())
    if art == "zahl":
        return str(int(text)) if re.fullmatch("[0-9]{1,4}", text) else None
    if art == "genau":
        return text
    return " ".join(re.sub(r"[.?!]$", "", text).split()).replace("’", "'").lower()


class FormuebungTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.aufgaben = laden("freifragen")
        cls.spur = {v["abschnitt"]: v for v in laden("antwortspuren")}
        cls.uebung = laden("formuebung")

    def test_lieferung(self):
        text = QUELLE.read_text(encoding="utf-8")
        self.assertEqual(text.count('"""'), 2)
        self.assertEqual(text.split('"""')[1].strip(),
                         (INHALT / "formuebung-v1.json").read_text(encoding="utf-8").strip())

    def test_zuordnung(self):
        self.assertEqual(len(self.uebung), 147)
        self.assertEqual(len({v["frage"] for v in self.uebung}), 147)
        for a, b in zip(self.aufgaben, self.uebung, strict=True):
            self.assertEqual((a["abschnitt"], a["frage"], a["format"]),
                             (b["abschnitt"], b["auftrag"], b["format"]))
            self.assertNotIn(b["frage"], (a["frage"], a["zeigen"], a["beispiel"]))
            self.assertNotIn(b["grund"], (a["grund"], a["vergleich"], a["beispiel"]))

    def test_kein_originaleintrag(self):
        for a, b in zip(self.aufgaben, self.uebung, strict=True):
            s = self.spur[a["abschnitt"]]
            alt = a["passend"] + a["abweichend"] + s["weitere"] + list(s["erneut"])
            verboten = {norm(w, a["art"]) for w in alt}
            for feld in ("passt", "anders"):
                self.assertNotIn(norm(b[feld], a["art"]), verboten, a["abschnitt"])

    def test_formate(self):
        for b in self.uebung:
            self.assertEqual(set(b), {"abschnitt", "frage", "passt", "anders", "grund", "auftrag", "format"})
            self.assertTrue(b["frage"].endswith("?") and b["grund"].endswith("."))
            self.assertNotEqual(b["passt"], b["anders"])
            for feld, klein, gross in [("frage", 24, 180), ("grund", 20, 175),
                                       ("passt", 1, 70), ("anders", 1, 70)]:
                text = b[feld]
                self.assertTrue(klein <= len(text) <= gross)
                self.assertEqual(text, text.strip())
                self.assertNotRegex(text, r"@|://|www\.|[<>\r\n\t]")

    def test_gezaehlte_hinweise(self):
        for a, b in zip(self.aufgaben, self.uebung, strict=True):
            if a["art"] == "zahl":
                self.assertRegex(b["passt"], "^[0-9]{1,4}$")
            if set(self.spur[a["abschnitt"]]["erneut"]):
                self.assertIn("«", b["grund"])
                self.assertIn("»", b["grund"])


if __name__ == "__main__":
    unittest.main()
