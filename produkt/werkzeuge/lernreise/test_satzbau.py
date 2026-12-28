"""Offene Tests der Satzpaare. Sie prüfen Daten und Verweise, keine Sprachkompetenz."""
from collections import Counter
import json
from pathlib import Path
import re
import unittest
import unicodedata


PRODUKT = Path(__file__).resolve().parents[2]
ORT = PRODUKT / "inhalte/lernreise"
QUELLE = PRODUKT / "Packages/Sources/TaskEngine"
REGISTER = PRODUKT.parent / "docs/lehrplan/primarstufe/FS.json"
PROFILE = {"FS1E": [21, 21, 8, 12], "FS1F": [20, 22, 10, 10],
           "FS2E": [0, 0, 34, 28], "FS2F": [0, 0, 36, 26]}


def eindeutig(paare):
    d = dict(paare)
    if len(d) != len(paare):
        raise ValueError("Schlüssel doppelt")
    return d


def lesen(p):
    return json.loads(p.read_text(encoding="utf-8"), object_pairs_hook=eindeutig)


def norm(t):
    t = unicodedata.normalize("NFC", t.casefold()).replace("’", "'").replace("|", " ")
    return re.sub(r"\s+([?!])", r"\1", " ".join(t.split()))


class SatzbauTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.teile = {k: lesen(ORT / f"satzbau-{k.lower()}-v1.json") for k in PROFILE}
        cls.paare = [b for teil in cls.teile.values() for b in teil]
        namen = ["sprache-"+k.lower() for k in PROFILE] + ["parallel-fremd", "zusatz-sprache"]
        cls.alt = [s for name in namen for s in lesen(ORT / f"{name}-v1.json") if s["code"].startswith("FS")]

    def test_vollstaendig_und_einmalig(self):
        codes = Counter(p["code"] for p in self.paare)
        self.assertEqual(len(self.paare), 248)
        self.assertEqual(len(codes), 248)
        self.assertEqual(codes, Counter(s["code"] for s in self.alt))
        for profil, gruppe in self.teile.items():
            self.assertEqual(len(gruppe), 62)
            self.assertTrue(all(b["code"].startswith(profil + ".") for b in gruppe))
            stufen = Counter(s["klasse"] for s in self.alt if s["code"].startswith(profil + "."))
            self.assertEqual([stufen[k] for k in range(3, 7)], PROFILE[profil])

    def test_alle_stufen_der_vier_profile(self):
        register = lesen(REGISTER)["eintraege"]
        for kanton, profile in [("LU", ("FS1E", "FS2F")), ("BE", ("FS1F", "FS2E"))]:
            codes = []
            for z in register:
                if z["kanton"] == kanton:
                    self.assertTrue(z["seiten"])
                    self.assertTrue(z["url"].startswith(f"https://{kanton.lower()}.lehrplan.ch/"))
                    codes.extend(z["code"] + "." + stufe for stufe in z["stufen2"])
            self.assertEqual(Counter(codes), Counter(x["code"] for p in profile for x in self.teile[p]))

    def test_bloecke_entsprechen_dem_katalog(self):
        for profil, inhalt in self.teile.items():
            text = (QUELLE / f"Satzbau{profil}.swift").read_text(encoding="utf-8")
            fund = re.findall(rf'    static let {profil.lower()} = #"""\n(.*?)\n"""#', text, re.S)
            self.assertEqual(len(fund), 1)
            self.assertEqual(json.loads(fund[0], object_pairs_hook=eindeutig), inhalt)

    def test_wort_in_beiden_zusammenhaengen(self):
        alt = {s["code"]: s for s in self.alt}
        for p in self.paare:
            s = alt[p["code"]]
            muster = r"(?<!\w)" + re.escape(norm(s["wort"])) + r"(?!\w)"
            for k in ["erst", "dann"]:
                self.assertRegex(norm(p[k]), muster, p["code"])
                self.assertNotEqual(norm(p[k]), norm(s["impuls"]), p["code"])

    def test_496_verschiedene_beispiele_und_sinnvolle_teile(self):
        alle = set()
        for b in self.paare:
            for k in ("erst", "dann"):
                teile = b[k].split("|")
                self.assertTrue(3 <= len(teile) <= 7, b["code"])
                self.assertEqual(len(teile), len(set(teile)), b["code"])
                self.assertTrue(all(t == t.strip() and any(c.isalpha() for c in t) for t in teile), b)
                text = norm(b[k])
                self.assertNotIn(text, alle, b["code"])
                self.assertLessEqual(len(text), 240)
                self.assertLessEqual(len(text.encode()), 1024)
                alle.add(text)
        self.assertEqual(len(alle), 496)

    def test_tipps_uebersetzungen_und_weitere_anwendung(self):
        for b in self.paare:
            self.assertEqual(set(b), set("code erst deutsch tipp dann wechsel frage".split()))
            self.assertTrue(all(t.strip() and "\n" not in t for t in b.values()))
            self.assertNotEqual(b["deutsch"], b["wechsel"])
            self.assertFalse(any("|" in b[k] for k in ["deutsch", "wechsel", "frage", "tipp"]))
        self.assertEqual(len(set(b["tipp"] for b in self.paare)), 248)
        self.assertEqual(len(set(b["frage"] for b in self.paare)), 248)


if __name__ == "__main__":
    unittest.main()
