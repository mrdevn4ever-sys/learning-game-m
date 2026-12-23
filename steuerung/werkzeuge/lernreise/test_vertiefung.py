"""Bezüge zum offenen Aufgabenbestand und zum eingefrorenen Swift-Code prüfen."""
from collections import Counter
from datetime import date
from hashlib import sha256
import json
from pathlib import Path
import re
import unittest
from urllib.parse import urlsplit

ROOT = Path(__file__).resolve().parents[3]
QUELLE = "produkt/Packages/Sources/TaskEngine/ReiseVertiefung.swift"
FAECHER = {"musik": "MU", "gestalten": "BG", "technik": "TTG",
           "sport": "BS", "informatik": "MI", "nmg": "NMG"}
ORTE = ("LU", "BE")


class Vertiefung(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        lehrplan = ROOT / "docs/lehrplan"
        cls.daten = json.loads((lehrplan / "vertiefung-v1.json").read_bytes())
        cls.alt = json.loads((lehrplan / "lernreise-v1.json").read_bytes())["karten"]
        cls.neu = cls.daten["karten"]

    def test_alle_ids_und_urspruenglicher_wortlaut(self):
        self.assertIs(self.daten["vollständig"], False)
        self.assertIs(self.daten["fachlicheFreigabe"], False)
        self.assertEqual(self.daten["datei"], QUELLE)
        quelle = (ROOT / QUELLE).read_bytes()
        self.assertEqual(sha256(quelle).hexdigest(), self.daten["dateiSha256"])
        ids = re.findall(r'\.init\(id: "([^"]+)"', quelle.decode("utf-8"))
        self.assertEqual(len(ids), 108)
        self.assertEqual(len(set(ids)), 108)
        self.assertEqual(ids, [k["id"] for k in self.neu])
        self.assertTrue(set(ids).isdisjoint(k["id"] for k in self.alt))
        self.assertEqual(Counter(tuple(k.split("-")[:2]) for k in ids),
                         Counter({(f, str(s)): 3 for f in FAECHER for s in range(1, 7)}))

    def test_alle_offenen_bezuege_mit_alternative_in_derselben_klasse(self):
        offen = [k["id"] for k in self.alt if k["id"].split("-")[0] in FAECHER
                 and k["LU"] is None and k["BE"] is None]
        self.assertEqual(len(offen), 25)
        paare = [(k["id"], k["alternativeZu"]) for k in self.neu if "alternativeZu" in k]
        self.assertCountEqual([alt for neu, alt in paare], offen)
        for neu, alt in paare:
            self.assertEqual(neu.split("-")[:2], alt.split("-")[:2])

    def test_beide_kantone_mit_quellen_und_aussagegrenzen(self):
        quellen = self.daten["quellen"]
        self.assertCountEqual([(q["kanton"], q["fach"]) for q in quellen],
                              [(ort, fach) for ort in ORTE for fach in FAECHER])
        for quelle in quellen:
            url = urlsplit(quelle["url"])
            self.assertEqual((url.scheme, url.netloc), ("https", quelle["kanton"].lower() + ".lehrplan.ch"))
            self.assertLessEqual(date.fromisoformat(quelle["ausgabe"]), date.fromisoformat(quelle["abruf"]))
            self.assertEqual(quelle["abruf"], self.daten["stand"])
        for ort in ORTE:
            for k in self.neu:
                self.assertTrue(k["bezug"].strip() and k["grenze"].strip())
                self.assertEqual(k[ort].split(".")[0], FAECHER[k["id"].split("-")[0]])
            self.assertEqual({k[ort] for k in self.neu if k["id"].startswith("nmg-")},
                             {f"NMG.{i}" for i in range(1, 13)})

    def test_zweitloesung_mit_gemischten_optionen(self):
        import random
        v2 = json.loads((ROOT / "docs/lehrplan/vertiefung-v2.json").read_bytes())
        self.assertIs(v2["fachlicheFreigabe"], False)
        self.assertEqual(v2["grundlage"], "vertiefung-v1.json")
        self.assertEqual(v2["ergaenzung"], "produkt/Packages/Sources/TaskEngine/NeueVertiefung.swift")
        self.assertEqual(sha256((ROOT / v2["ergaenzung"]).read_bytes()).hexdigest(), v2["sha256"])
        self.assertEqual(v2["mischung"], 319114)
        generator = random.Random(v2["mischung"])
        neu = {}
        for quelle, anzahl in [(QUELLE, 108), (v2["ergaenzung"], 13)]:
            daten = re.findall(r'\.init\(id: "([^"]+)".*?frage: ("[^"]+"),\s*antworten: (\[.*?\]), richtig: (\d)',
                               (ROOT / quelle).read_text(encoding="utf-8"), re.S)
            self.assertEqual(len(daten), anzahl)
            for kennung, frage, roh, index in daten:
                optionen = json.loads(roh)
                self.assertEqual(len(set(optionen)), 3)
                ziel = optionen[int(index)]
                generator.shuffle(optionen)
                if kennung.endswith("-v2"):
                    alt = kennung[:-1] + "1"
                    self.assertEqual(v2["ersatz"][alt], kennung)
                    self.assertIn(alt, neu)
                else:
                    alt = kennung
                neu[alt] = (kennung, json.loads(frage), optionen, ziel)
        self.assertEqual(list(neu), [k["id"] for k in self.neu])
        self.assertEqual(len(v2["ersatz"]), 13)
        self.assertEqual(len(set(row[1] for row in neu.values())), 108)
        reihe = list(neu.values())
        generator.shuffle(reihe)
        self.assertEqual(len(v2["zweitwahl"]), 108)
        for (kennung, _, optionen, ziel), wahl in zip(reihe, v2["zweitwahl"], strict=True):
            self.assertIn(wahl, (0, 1, 2))
            self.assertEqual(optionen[wahl], ziel, kennung)
