"""Offene Gegenproben für die 248 Anwendungen nach einer Wortkarte."""
from collections import Counter
import csv
import json
from pathlib import Path
import re
import unicodedata
import unittest

ROOT = Path(__file__).resolve().parents[3]
KATALOG = ROOT / "produkt/inhalte/lernreise/lueckensaetze-v1.json"
SWIFT = ROOT / "produkt/Packages/Sources/TaskEngine/Lueckentexte.swift"
TABELLE = ROOT / "docs/lehrplan/satzbau.tsv"


def norm(text):
    text = unicodedata.normalize("NFC", text.lower().replace("’", "'"))
    return re.sub(r"\s+([?!])", r"\1", " ".join(text.split()))


def pruefen(zeile, karte, alt):
    if set(zeile) != {"code", "satz", "deutsch", "tipp"} or zeile["code"] != karte[3]:
        raise ValueError("Kennung")
    if not all(isinstance(v, str) and v and v == v.strip() and len(v) <= 180
               and not re.search(r"[\x00-\x1f<>]|https?://", v) for v in zeile.values()):
        raise ValueError("Text")
    m = re.fullmatch(r"([^\[\]]*)\[([^\[\]]+)\]([^\[\]]*)", zeile["satz"])
    if m is None or m[2].strip() != m[2] or norm(m[2]) != norm(karte[5]):
        raise ValueError("Ausdruck")
    if not any(c.isalpha() for c in m[1]+m[3]) or not zeile["deutsch"][-1] in ".?!":
        raise ValueError("Kontext")
    if norm(m[2]) in norm(zeile["tipp"]) or norm(m[2]) in norm(m[1]+m[3]):
        raise ValueError("Lösung sichtbar")
    text = norm("".join(m.groups()))
    if text in alt or text[-1] not in ".?!":
        raise ValueError("Beispiel")
    return text


class Luecken(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.daten = json.loads(KATALOG.read_text(encoding="utf-8"))
        with TABELLE.open(encoding="utf-8") as f:
            cls.karten = list(csv.reader(f, delimiter="\t"))[1:]
        cls.alt = {norm(s) for k in cls.karten for s in k[7:9]}

    def test_kanton_klasse_und_ein_eigener_satz_je_karte(self):
        self.assertEqual(len(self.daten), 248)
        self.assertEqual(len(self.karten), 248)
        self.assertEqual(len(self.alt), 496)
        self.assertEqual(Counter(k[1] for k in self.karten), {k: 62 for k in ("FS1E", "FS1F", "FS2E", "FS2F")})
        neu = set()
        for z, k in zip(self.daten, self.karten, strict=True):
            self.assertEqual(k[0], "BE" if k[1] in ("FS1F", "FS2E") else "LU")
            self.assertIn(int(k[2]), range(3 if k[1].startswith("FS1") else 5, 7))
            neu.add(pruefen(z, k, self.alt))
        self.assertEqual(len(neu | self.alt), 744)

    def test_eingebettete_fassung(self):
        block, = re.findall(r'#"""(.*?)"""#', SWIFT.read_text(encoding="utf-8"), re.S)
        self.assertEqual(json.loads(block), self.daten)

    def test_kennungen_und_antworten_vertauschen(self):
        for i, (z, k) in enumerate(zip(self.daten, self.karten, strict=True)):
            alt = self.daten[i-1]
            with self.assertRaisesRegex(ValueError, "Kennung"):
                pruefen({**z, "code": alt["code"]}, k, self.alt)
            with self.assertRaisesRegex(ValueError, "Ausdruck"):
                pruefen({**z, "satz": z["satz"].replace("[", "[fremd ")}, k, self.alt)

    def test_verdeckte_aufgabe_und_neuer_kontext(self):
        for z, k in zip(self.daten, self.karten, strict=True):
            for feld, wert in [("tipp", k[5]), ("satz", "[" + k[5] + "]"),
                               ("satz", z["satz"].replace("]", "")), ("deutsch", "")]:
                with self.assertRaises(ValueError):
                    pruefen({**z, feld: wert}, k, self.alt)

    def test_varianten_nur_an_der_passenden_stelle(self):
        varianten = json.loads((KATALOG.parent / "lueckenvarianten-v1.json").read_text(encoding="utf-8"))
        block, = re.findall(r'#"""(.*?)"""#', (SWIFT.parent / "Lueckenvarianten.swift").read_text(encoding="utf-8"), re.S)
        self.assertEqual(json.loads(block), varianten)
        self.assertEqual(len(varianten), 50)
        self.assertEqual(len({z["code"] for z in varianten}), 50)
        alle = {z["code"]: z for z in self.daten}
        sätze = set(self.alt)
        sätze.update(norm(z["satz"].replace("[", "").replace("]", "")) for z in self.daten)
        for v in varianten:
            k = alle[v["code"]]
            self.assertEqual(k["satz"], v["satz"])
            self.assertNotIn(norm(v["alternative"]), norm(k["tipp"]))
            self.assertTrue(20 <= len(v["vergleich"]) <= 180)
            self.assertFalse(re.search(r"[\[\]\t\n\r<>]", v["alternative"]+v["vergleich"]))
            sätze.add(norm(re.sub(r"\[.*?\]", v["alternative"], k["satz"])))
        self.assertEqual(len(sätze), 794)
