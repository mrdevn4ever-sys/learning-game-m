"""Getrennte Sprachprobe für die 16 öffentlichen Nachrichten.

Die Vergleichssprache wird aus Satzteilen und Satzrahmen gebildet. Die
Probe führt keinen Swift-Code aus und trifft kein Urteil zur Aussprache.
"""
from itertools import permutations, product
import json
from pathlib import Path
import re
import unicodedata
import unittest

ORT = Path(__file__).resolve().parent
WURZEL = ORT.parents[3]
P = "produkt/Packages/Sources/TaskEngine/SprachmittlungInhalt.swift"


def wörter(text):
    text = unicodedata.normalize("NFC", text.lower())
    return " ".join(re.sub(r"[,!;]|(?<!\d)\.|\.(?!\d)", " ", text).split())


def formen(teil, anders):
    varianten = teil["verwechselt" if anders else "formen"]
    return "(?:" + "|".join(re.escape(wörter(t)) for t in varianten) + ")"


def grammatik(m):
    teile = m["teile"]
    n = len(teile)
    alle = tuple(range(n))
    muster = []
    for länge in range(1, n + 1):
        for reihe in permutations(alle, länge):
            for falsch in product((False, True), repeat=länge):
                wortlaut = r" (?:und (?:zwar )?)?".join(formen(teile[i], f) for i, f in zip(reihe, falsch))
                falls = [i for i, f in zip(reihe, falsch) if f]
                if länge < n:
                    wert = "offen" if falls else "fehlt"
                elif falls:
                    wert = f"prüfe {falls[0]}" if len(falls) == 1 else "offen"
                elif m["reihenfolge"] and reihe != alle:
                    wert = "weg"
                else:
                    wert = "passt"
                muster.append((re.compile(wortlaut), wert))
    rahmen = [("", "")]
    for r in m["rahmen"]:
        a, b = wörter(r["anfang"]), wörter(r["ende"])
        rahmen.append((a + " " if a else "", " " + b if b else ""))

    def einordnen(satz):
        if len(satz) > 200 or len(satz.encode()) > 1024:
            return "zu lang"
        wortlaut = wörter(satz)
        gültig = set()
        for a, b in rahmen:
            if wortlaut.startswith(a) and wortlaut.endswith(b):
                kern = wortlaut[len(a):len(wortlaut) - len(b)]
                gültig.update(wert for ausdruck, wert in muster if ausdruck.fullmatch(kern))
        return gültig.pop() if len(gültig) == 1 else "offen"

    return einordnen


def laden(wurzel):
    quelle = json.loads((wurzel / "produkt/inhalte/lernreise/sprachmittlung-v1.json").read_bytes())
    swift = (wurzel / P).read_text(encoding="utf-8").split('#"""')[1].split('"""#')[0]
    serien = json.loads(swift)
    if serien != quelle["familien"]:
        raise ValueError("Nachrichten in Quelle und App weichen ab")
    return {s["id"] + "-" + str(i): m for s in serien for i, m in enumerate(s["meldungen"])}


def messen(wurzel, fälle):
    nachrichten = laden(wurzel)
    if len(fälle) != 16 or len(nachrichten) != 16 or {p["id"] for p in fälle} != nachrichten.keys():
        raise ValueError("Unvollständige Nachrichtenpaare")
    befund = []
    for p in fälle:
        m = nachrichten[p["id"]]
        einordnen = grammatik(m)
        if (p["ton"], p["auftrag"]) != (m["ton"], m["auftrag"]):
            raise ValueError("Geänderter Auftrag")
        befund.append((p["id"], einordnen(p["kurz"]), einordnen(p["frei"]), einordnen(p["falsch"])))
    return befund


class Nachrichtentest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.fälle = json.loads((ORT / "postsaetze.json").read_bytes())
        cls.texte = laden(WURZEL)
        cls.erkennen = {i: grammatik(m) for i, m in cls.texte.items()}

    def test_alle_sinneinheiten_und_zwei_ausdrucksweisen(self):
        befund = messen(WURZEL, self.fälle)
        for p, (id_, kurz, lang, falsch) in zip(self.fälle, befund):
            with self.subTest(nachricht=id_):
                self.assertEqual(id_, p["id"])
                self.assertNotEqual(wörter(p["kurz"]), wörter(p["frei"]))
                self.assertEqual((kurz, lang), ("passt", "passt"))
                self.assertEqual(falsch, "prüfe " + str(p["stelle"]))
                for text in [p["kurz"], p["frei"]]:
                    self.assertEqual(self.erkennen[id_]("nicht " + text), "offen")
                    self.assertEqual(self.erkennen[id_](text + " oder " + p["falsch"]), "offen")

    def test_satzrahmen_schlucken_keine_fremden_angaben(self):
        for id_, m in self.texte.items():
            einordnen = self.erkennen[id_]
            wahl = [t["formen"][0] for t in m["teile"]]
            for paar in m["rahmen"] + [dict(anfang="", ende="")]:
                a, b = paar["anfang"], paar["ende"]

                def satz(kern):
                    return " ".join((a, kern, b)).strip()

                with self.subTest(nachricht=id_, anfang=a, ende=b):
                    for verbindung in (" ", ", und ", ", und zwar "):
                        self.assertEqual(einordnen(satz(verbindung.join(wahl))), "passt")
                    for zusatz in (" nicht ", " ohne ", " oder ", " statt ", " und zwar kein "):
                        self.assertEqual(einordnen(satz(zusatz.join(wahl))), "offen")
                    for i, teil in enumerate(m["teile"]):
                        kopie = wahl.copy()
                        kopie[i] = teil["verwechselt"][0]
                        self.assertEqual(einordnen(satz(" und ".join(kopie))), "prüfe " + str(i))
                        kopie.pop(i)
                        self.assertEqual(einordnen(satz(" und ".join(kopie))), "fehlt")
                    if m["reihenfolge"]:
                        self.assertEqual(einordnen(satz(" und ".join(reversed(wahl)))), "weg")

    def test_weitere_satzvarianten_mit_und_ohne_verneinung(self):
        for p in self.fälle:
            with self.subTest(nachricht=p["id"]):
                prüfen = self.erkennen[p["id"]]
                self.assertEqual(prüfen(p["antwort"]), "passt")
                self.assertEqual(prüfen(p["verneint"]), "offen")

    def test_eingaben_auch_im_swift_test(self):
        codes = (WURZEL / "produkt/Packages/Tests/TaskEngineTests/SprachmittlungTests.swift").read_text(encoding="utf-8")
        for fall in self.fälle:
            for k in ("kurz", "frei", "falsch", "antwort", "verneint"):
                with self.subTest(nachricht=fall["id"], feld=k):
                    self.assertIn(json.dumps(fall[k], ensure_ascii=False), codes)

    def test_auftragswechsel_und_doppelte_faelle_fallen_auf(self):
        for tausch in (self.fälle[:-1], self.fälle[:-1] + self.fälle[:1],
                       [dict(self.fälle[0], ton=self.fälle[1]["ton"])] + self.fälle[1:]):
            with self.assertRaises(ValueError):
                messen(WURZEL, tausch)

    def test_zeitangaben_bei_zuegen_brauchen_eine_tageszeit(self):
        for nr in (0, 1):
            name = f"englisch-6-post-v1-{nr}"
            m = self.texte[name]
            self.assertIn("Vormittag", m["auftrag"])
            ohne = [dict(p, auftrag=p["auftrag"].removeprefix("Der Zug fährt am Vormittag. "))
                    if p["id"] == name else p for p in self.fälle]
            with self.assertRaisesRegex(ValueError, "Geänderter Auftrag"):
                messen(WURZEL, ohne)

    def test_zeitangaben_und_verwechslungen_bleiben_getrennt(self):
        ziele = [
            ("englisch-6-post-v1-0", "ab Gleis drei", "08.40", "08.14", 0),
            ("englisch-6-post-v1-1", "Gleis fünf", "09:50", "09:15", 1),
            ("franzoesisch-5-post-v1-0", "Mittwoch, sechs Kinder", "16:00", "06:00", 1),
            ("franzoesisch-5-post-v1-1", "Sieben Kinder, Freitag", "17.00", "07.00", 2),
            ("franzoesisch-6-post-v1-0", "Dienstag vor der Bibliothek", "16:00", "17:00", 1),
            ("franzoesisch-6-post-v1-1", "Vor dem Bahnhof am Donnerstag", "17:00", "16:00", 2),
        ]
        for kennung, rest, ziel, irrtum, stelle in ziele:
            lese = self.erkennen[kennung]
            with self.subTest(kennung=kennung):
                self.assertEqual(lese(rest), "fehlt")
                for endung in ("", " Uhr"):
                    for zeit, soll in ((ziel, "passt"), (irrtum, f"prüfe {stelle}")):
                        angabe = "um " + zeit + endung
                        self.assertEqual(lese(rest + " " + angabe), soll)
                        self.assertEqual(lese(angabe + " " + rest), soll)
                        self.assertEqual(lese(rest + " nicht " + angabe), "offen")
                        self.assertEqual(lese(rest + " " + angabe + " oder " + ziel), "offen")

    def test_kein_treffer_durch_blosses_kopieren(self):
        for id_, m in self.texte.items():
            erkennen = self.erkennen[id_]
            partner = id_[:-1] + str(1 - int(id_[-1]))
            for text in (m["auftrag"], m["tipp"], m["ordnung"], m["ton"], self.texte[partner]["beispiel"]):
                with self.subTest(nachricht=id_, text=text):
                    self.assertEqual(erkennen(text), "offen")
            self.assertEqual(erkennen(m["beispiel"]), "passt")
            self.assertEqual(erkennen("x" * 201), "zu lang")


if __name__ == "__main__":
    unittest.main()
