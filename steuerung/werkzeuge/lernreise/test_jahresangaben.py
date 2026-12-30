"""Prüft die öffentliche Aufgabenlesung. Keine Aussage über Lernen oder Gerätebedienung."""
from pathlib import Path
import json
import re
import unittest

ROOT = Path(__file__).resolve().parents[3]
KERN = ROOT / "produkt/Packages/Sources/TaskEngine"
BLATT = ROOT / "produkt/App/Chnobel/Views/PruefheftView.swift"
DATEN = Path(__file__).with_name("jahreslesung-v1.json")


def eindeutig(paare):
    paare = list(paare)
    werte = dict(paare)
    if len(werte) != len(paare):
        raise ValueError("Doppelter Schlüssel")
    return werte


def angaben(quelle, art):
    anfang = "    var " + art + ": String? {\n        switch bezug {\n"
    if quelle.count(anfang) != 1:
        raise ValueError(art)
    block = quelle.split(anfang)[1].split("        default: nil\n        }", 1)[0]
    paare = []
    for zeile in block.splitlines():
        treffer = re.fullmatch(r'        case "([^"]+)": "([^"\\]+)"', zeile)
        if treffer is None:
            raise ValueError(art + " nicht eindeutig")
        paare.append(treffer.groups())
    return eindeutig(paare)


def prüfen(soll, texte, auswahl):
    if set(texte) != set(soll):
        raise ValueError("Zuordnung")
    for code, t in texte.items():
        if not (t == soll[code] and t == " ".join(t.split()) and 10 <= len(t) <= 180
                and t.count("«") == t.count("»") and not set(t) & set(chr(223) + ":;|")):
            raise ValueError("Zusatz " + code)
        aufgabe = auswahl[code]
        if any(w in t for w in (aufgabe["grund"], aufgabe["probe"], aufgabe["beispiel"])):
            raise ValueError("Vorweggenommenes Beispiel")
    if len(set(texte.values())) != len(texte):
        raise ValueError("Gleicher Zusatz")


def formen(text):
    normal = " ".join(c for c in text.lower().translate(str.maketrans("", "", '«»„“”"')).split())
    if normal.endswith((".", "?")):
        normal = normal[:-1].rstrip()
    if normal.startswith("stimmt das ? "):
        return "stimmt das? " + normal[len("stimmt das ? "):]
    return normal


class Angaben(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.d = json.loads(DATEN.read_text(), object_pairs_hook=eindeutig)
        cls.j = eindeutig((t["id"], t) for t in cls.d["jahresaufgaben"])
        inhalt = (KERN / "Jahresinhalt.swift").read_text().split('"""')[1]
        cls.a = eindeutig((t["bezug"], t) for t in json.loads(inhalt, object_pairs_hook=eindeutig))
        cls.q = (KERN / "Jahresfrage.swift").read_text()
        cls.karten = eindeutig((t[0], t) for t in (
            z.strip().split("|") for z in (KERN / "Lektionsheft.swift").read_text().splitlines()
            if z.count("|") == 12))

    def test_erste_wahl_ohne_schluessel(self):
        self.assertIs(self.d["freigabe"], False)
        self.assertIs(self.d["unabhängigeAbnahme"], False)
        self.assertEqual(len(self.a), 64)
        self.assertEqual(set(self.a), set(self.j))
        self.assertEqual({z["fach"] for z in self.a.values()},
                         set("mathematik deutsch englisch franzoesisch nmg informatik musik gestalten technik sport bne".split()))
        anders = 0
        for id_, z in self.j.items():
            a = self.a[id_]
            self.assertEqual(z["frage"], a["frage"])
            self.assertCountEqual(z["wahl"], a["antworten"])
            anders += z["wahl"] != a["antworten"]
            self.assertIs(type(z["wahlNr"]), int)
            self.assertIn(z["wahlNr"], (0, 1))
            self.assertEqual(a["antworten"][a["richtig"]], z["wahl"][z["wahlNr"]], id_)
        self.assertEqual(anders, 37)

    def test_kontrollfrage_und_transfer(self):
        fälle = [("kontrollrahmen", "kontrollrahmen", 6), ("zweiterRahmen", "wechselErgänzung", 51)]
        for art, feld, zahl in fälle:
            soll = {k: z[feld] for k, z in self.j.items() if z[feld] is not None}
            self.assertEqual(len(soll), zahl)
            zeilen = angaben(self.q, art)
            prüfen(soll, zeilen, self.a)
            for i, (k, t) in enumerate(zeilen.items()):
                if feld == "kontrollrahmen":
                    for antwort in self.a[k]["antworten"]:
                        self.assertNotIn(antwort, t)
                for variante in [t + " heute", list(zeilen.values())[i - 1], self.a[k]["probe"], None]:
                    falsch = zeilen.copy()
                    if variante is None:
                        del falsch[k]
                    else:
                        falsch[k] = variante
                    with self.assertRaises(ValueError):
                        prüfen(soll, falsch, self.a)
        offen = [t for t in self.j.values() if t["alleinOffen"]]
        self.assertEqual(len(offen), 33)
        self.assertEqual(sum(t["mitAuftragOffen"] for t in offen), 5)
        self.assertTrue(all(t["wechselErgänzung"] for t in offen))

    def test_unterrichtsbeispiele(self):
        angabe = angaben(self.q, "kontrollrahmen")
        w = angaben(self.q, "zweiterRahmen")
        self.assertIn("Anzahl aller Steine", angabe["mathematik-5-praxis-v1"])
        self.assertIn("ganz aus", angabe["mathematik-2-praxis-v1"])
        self.assertIn("Mittelwert aller fünf", w["nmg-6-praxis-v1"])
        self.assertIn("2 Grad unter", self.a["nmg-6-praxis-v1"]["probe"])
        self.assertEqual(5 - (sum([1, 3, 4, 0, 7]) / 5), 2)
        self.assertIn("1 heisst voll", w["informatik-4-praxis-v1"])
        self.assertIn("001, 001", self.a["informatik-4-praxis-v1"]["probe"])
        self.assertEqual(56 - (32 + 20 + 5), -1)
        self.assertIn("Ein Franken fehlt", self.a["bne-4-praxis-v1"]["probe"])
        self.assertIn("Fehlt dein Plan", w["sport-1-praxis-v1"])
        self.assertIn("Fehlt dein Aushang", w["gestalten-6-praxis-v1"])
        self.assertIn("zwei neue Runden", w["bne-1-praxis-v1"])
        self.assertIn("eine neue Hülle", w["technik-2-praxis-v1"])
        self.assertIn("Fehlt dein erster Vorschlag", w["deutsch-6-praxis-v1"])

    def test_nachlesung_nach_der_pause(self):
        lesen = self.d["nachlesung"]
        alt = eindeutig((t["id"], t["angabe"]) for t in lesen["vorÄnderung"])
        self.assertEqual(len(lesen["rückgriff"]), 6)
        self.assertEqual(len(lesen["einzelheiten"]), 3)
        self.assertEqual(len(alt), 9)
        self.assertEqual(set(alt), set(lesen["rückgriff"] + lesen["einzelheiten"]))
        w = angaben(self.q, "zweiterRahmen")
        self.assertEqual(sum(t is None for t in alt.values()), 4)
        for k, text in alt.items():
            self.assertTrue(w[k] and w[k] != text)
        self.assertIn("zehn Knöpfen", w["mathematik-2-praxis-v1"])
        self.assertIn("Fundzettel", w["deutsch-2-praxis-v1"])
        self.assertIn("räumt vor dem Wechsel auf", w["bne-2-praxis-v1"])
        self.assertIn("Querfaden", w["technik-3-praxis-v1"])
        self.assertIn("zwei Wege", w["sport-3-praxis-v1"])
        self.assertIn("das Licht", w["nmg-4-praxis-v1"])
        self.assertIn("zwei und vier", w["musik-4-praxis-v1"])
        self.assertIn("erscheint oder ausbleibt", w["informatik-5-praxis-v1"])
        self.assertIn("Umfang und die Fläche", w["mathematik-5-garten-v1"])
        self.assertEqual(4 * 10 + 3 - 7, 36)
        self.assertEqual(4 * 4, 2 * 8)
        self.assertNotEqual(4 * 4, 2 * (2 + 8))

    def test_anzeige_vorlesen_und_bericht(self):
        v = BLATT.read_text()
        for weg, ende in [("kontrolle", "vergleich"), ("rückschau", "kleineFrage")]:
            code = v.split("private func " + weg + "(", 1)[1].split("private func " + ende + "(", 1)[0]
            reihe = ['Text(aufgabe.frage)', 'hören(aufgabe.frage, "Prüffrage")',
                     'rahmen(aufgabe.kontrollrahmen, "Prüffrage")', 'ForEach(aufgabe.antworten.indices']
            for t in reihe:
                self.assertEqual(code.count(t), 1)
            self.assertEqual(sorted(reihe, key=code.index), reihe)
        rahmen = v.split("private func rahmen(", 1)[1].split("private func wechselhilfen(", 1)[0]
        self.assertIn("Text(text)", rahmen)
        self.assertIn('hören(text, titel + " · Zusatz zur Aufgabe")', rahmen)
        self.assertIn('rahmen(aufgabe.zweiterRahmen, "Zweiter Auftrag")', v)
        bericht = (KERN / "Jahresmappe.swift").read_text()
        self.assertRegex(bericht, r'if abgabe != nil \{\s+s.append\(aufgabe.frage\)\s+if let zusatz = aufgabe.kontrollrahmen \{')
        self.assertEqual(bericht.count("aufgabe.kontrollrahmen"), 1)

    def test_aussagen_und_karten(self):
        blatt = ROOT / "docs/lehrplan"
        register = [x.split("\t") for x in (blatt / "aussageproben.tsv").read_text().splitlines()[1:]]
        ids = {t["id"] for t in json.loads((blatt / "ersatz-v2.json").read_text())["karten"]}
        alt = eindeutig((x["id"], x) for x in self.d["behauptungen"])
        neu = self.d["zweiteLesung"]
        self.assertEqual(len(ids), 25)
        self.assertEqual(len(register), 50)
        self.assertEqual(set(alt), set(self.karten))
        self.assertEqual({x[0] for x in register if x[1]}, ids)
        abweichend = set()
        for r in register:
            k = self.karten[r[0]]
            self.assertEqual(len(r), 15)
            self.assertEqual([r[5], r[6], *r[8:]], [k[7], k[2], k[5], k[6], *k[8:]])
            self.assertEqual(r[7], {"0": "nein", "1": "ja"}[k[1]])
            if alt[r[0]]["ersteAntwort"] != r[7]:
                abweichend.add(r[0])
            if r[0] in neu:
                self.assertNotEqual(alt[r[0]]["ursprung"], k[2])
                self.assertEqual(neu[r[0]], r[7])
            else:
                self.assertEqual(alt[r[0]]["ursprung"], k[2])
        self.assertEqual(abweichend, {"sport-1-richtung-v2"})
        self.assertEqual(set(neu), abweichend | {k for k, x in alt.items() if x["einwand"]})

    def test_suche_mit_beiden_fassungen(self):
        alt = {x["id"]: x["ursprung"] for x in self.d["behauptungen"] if x["id"] in self.d["zweiteLesung"]}
        code = (KERN / "Lernsuche.swift").read_text()
        liste = code.split("static let frühereAussagen: [String: String] = [", 1)[1].split("\n    ]", 1)[0]
        self.assertEqual(eindeutig(re.findall(r'^        "([^"]+)": "([^"]+)",$', liste, re.M)), alt)
        index = {}
        for k, zeile in self.karten.items():
            texte = [zeile[7], zeile[2], "Stimmt das? " + zeile[2]]
            if k in alt:
                texte.extend([alt[k], "Stimmt das? " + alt[k]])
            for t in texte:
                self.assertLessEqual(len(t), 160)
                self.assertLessEqual(len(t.encode()), 600)
                self.assertNotIn(formen(t), index)
                index[formen(t)] = k
        self.assertEqual(len(index), 160)


if __name__ == "__main__":
    unittest.main()
