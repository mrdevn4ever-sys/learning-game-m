"""Prüfe die Berichtsprüfung mit selbst aufgebauten Fällen für echte Heftfragen.

Die Proben verwenden weder den Swift-Export noch die Fallfolgen, Textbausteine
oder JSON-Hilfen des Prüfers. Sie sind keine Belege für das Verhalten der App.
"""

import json
import unittest
from copy import deepcopy
from pathlib import Path

from heftdaten import lesen
from vergleich import auswerten, vergleichen


_WURZEL = next(p for p in Path(__file__).resolve().parents if (p / "docs" / "lehrplan").is_dir())

# Fall, Versuch, tatsächlich benutzter Buchstabe im Druckheft, Eingabeweg
_FÄLLE = (
    ("wahl0", 1, "A", "Taste"),
    ("nochmals0", 2, "A", "Taste"),
    ("drittes0", 3, "A", "Taste"),
    ("anders0", 4, "B", "frei"),
    ("vertauscht0", 1, "B", "Taste"),
    ("frei0", 1, "A", "frei"),
    ("gesehen0", 1, "A", "danach"),
    ("wahl1", 1, "B", "Taste"),
    ("nochmals1", 2, "B", "Taste"),
    ("drittes1", 3, "B", "Taste"),
    ("anders1", 4, "A", "frei"),
    ("vertauscht1", 1, "A", "Taste"),
    ("frei1", 1, "B", "frei"),
    ("gesehen1", 1, "B", "danach"),
)

# Die Eingabeart ist pro Beispiel festgelegt, unabhängig von der Heuristik des Prüfers.
_BEISPIELE = (
    ("BE", "D.2.C.1.c", "wort"),
    ("LU", "MA.1.A.3.a", "zahl"),
    ("BE", "MA.1.A.2.g", "zahl"),
    ("LU", "MA.1.A.1.h", "zahl"),
    ("BE", "MA.1.A.3.f", "bruch"),
    ("LU", "D.2.B.1.d", "wort"),
    ("BE", "D.6.A.1.f", "wort"),
    ("BE", "FS1F.5.E.1.b", "wort"),
    ("LU", "MA.3.A.1.f", "zahl"),
    ("BE", "MA.1.B.2.f", "zahl"),
)
_SICHTBAR = "Die Antwortmöglichkeiten waren schon sichtbar."
_EINGABE = "Eigene Eingabe nach geöffneter Auswahl."
_VERGLEICH = "Zeige in der Frage, woran du die passende Antwort erkennst."


def _probe(q, eingabe, zusatz=""):
    spuren = []
    land = "Bern" if q["kanton"] == "BE" else "Luzern"
    richtig = q["antworten"][q["richtig"]]
    for fall, versuch, buchstabe, weg in _FÄLLE:
        antwort = q["antworten"]["AB".index(buchstabe)]
        passt = antwort == richtig
        art = "wahl" if weg == "Taste" else eingabe
        if art == "wahl":
            urteil = "Gewählte Antwort"
            ergebnis = "Deine Wahl passt." if passt else "Vergleiche die beiden Antworten."
            bezug = "Vergleiche deine Wahl mit der Frage."
        elif art == "zahl":
            urteil = "Eingegebener Zahlenwert"
            ergebnis = "Deine Zahl passt." if passt else "Deine Zahl hat einen anderen Wert."
            bezug = "Deine Zahl hat denselben Wert wie der andere Vorschlag."
        else:
            urteil = "Eingegebener Bruchwert" if art == "bruch" else "Eingegebene Antwort"
            ergebnis = "Deine Eingabe passt." if passt else "Schau dir den Unterschied an."
            bezug = ("Dein Bruch hat den Wert des anderen Vorschlags." if art == "bruch"
                     else "Deine Eingabe passt zum anderen Vorschlag.")

        erklärung = f"Hier passt «{richtig}». {q['grund']}{zusatz}"
        hilfen = "Geöffnete Hilfen zum Auftrag · 0 von 3."
        if weg == "Taste":
            erklärung = f"Gewählt wurde «{antwort}». " + erklärung
        if weg == "danach":
            erklärung += " " + _SICHTBAR
            hilfen += " " + _EINGABE
        if not passt:
            erklärung += " " + _VERGLEICH
        bericht = "\n".join((
            f"{land} · {q['klasse']}. Klasse · {q['code']} · Probe · Versuch {versuch}",
            q["frage"], urteil + (" passt." if passt else " weicht ab."), erklärung, hilfen,
            "Prüfzeile zum Auftrag.", "Prüfzeile zur Station.",
        ))
        spur = dict(fall=fall, nummer=versuch, antwort=antwort, passt=passt,
                    typ="wort" if art == "bruch" else art, offen=weg == "Taste",
                    nachAuswahl=weg == "danach", ergebnis=ergebnis, bericht=bericht,
                    erklärung=erklärung)
        if not passt:
            tipp, schritt, grund = q["impuls"], q["schritt"], q["grund"]
            rat, mehr = tipp, schritt
            if versuch == 2:
                rat, mehr = schritt, tipp
                bezug = "Du hast zweimal dieselbe Antwort gewählt. Probiere diesen Weg."
            elif versuch == 3:
                rat, mehr = grund, f"{tipp} {schritt}"
                bezug = ("Du hast es mehrmals versucht. Erkläre die Lösung jemandem in deinen Worten. "
                         "Was entscheidet zwischen den beiden Antworten?")
            spur.update(impuls=tipp, schritt=schritt, grund=grund, rat=rat,
                        zusätzlich=mehr, begründung=bezug)
            if weg != "Taste":
                spur["anderer"] = antwort
        spuren.append(spur)
    return dict(kanton=q["kanton"], klasse=q["klasse"], code=q["code"], frage=q["frage"],
                leer=True, unbekannt=True, vorWahl=True, spuren=spuren)


def _json(probe):
    return json.dumps(probe, ensure_ascii=False) + "\n"


class VergleichTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        fragen = {(q["kanton"], q["code"]): q for q in lesen(_WURZEL)}
        cls.proben = {}
        for kanton, code, eingabe in _BEISPIELE:
            q = fragen[kanton, code]
            cls.proben[code] = (q, _probe(q, eingabe))

    def test_unabhängige_proben(self):
        fragen, zeilen = [], []
        for q, d in self.proben.values():
            with self.subTest(code=q["code"]):
                auswerten(q, d)
                fragen.append(q)
                zeilen.append(_json(d))
        self.assertEqual(list(vergleichen(fragen, zeilen)), list(self.proben.values()))

    def test_kopf_und_abgewiesene_eingaben(self):
        q, d = self.proben["MA.1.A.3.a"]
        for feld, falsch in (("leer", False), ("unbekannt", False), ("vorWahl", False),
                             ("leer", 1), ("klasse", True), ("klasse", 1.0), ("kanton", "BE"),
                             ("code", "MA.1.A.3.b"), ("frage", "Andere Frage?"), ("fremd", None)):
            with self.subTest(feld=feld, falsch=falsch), self.assertRaises(ValueError):
                auswerten(q, {**d, feld: falsch})
        for feld in d:
            with self.subTest(fehlt=feld), self.assertRaises(ValueError):
                auswerten(q, {k: v for k, v in d.items() if k != feld})

    def test_fälle_fehlen_doppelt_vertauscht(self):
        q, d = self.proben["D.2.C.1.c"]
        s = d["spuren"]
        for falsch in (s[1:], s + [s[0]], [s[1], *s[1:]], [s[1], s[0], *s[2:]]):
            with self.subTest(anfang=falsch[0]["fall"], anzahl=len(falsch)), self.assertRaises(ValueError):
                auswerten(q, {**d, "spuren": falsch})

    def _verwerfe(self, code, fall, feld, fehler):
        q, d = self.proben[code]
        kopie = deepcopy(d)
        spur = next(s for s in kopie["spuren"] if s["fall"] == fall)
        if callable(fehler):
            fehler = fehler(spur[feld])
        self.assertNotEqual(spur.get(feld), fehler, (code, fall, feld))
        spur[feld] = fehler
        with self.assertRaises(ValueError):
            auswerten(q, kopie)

    def test_antwort_und_hilfefolge(self):
        code = "D.2.C.1.c"
        q, _ = self.proben[code]
        for fall, feld, falsch in (
            ("wahl0", "antwort", "geduldig"),
            ("wahl0", "passt", True),
            ("wahl0", "impuls", q["schritt"]),
            ("wahl0", "schritt", q["impuls"]),
            ("wahl0", "grund", q["frage"]),
            ("wahl0", "rat", q["grund"]),
            ("nochmals0", "rat", q["impuls"]),
            ("drittes0", "rat", q["schritt"]),
            ("drittes0", "zusätzlich", q["impuls"]),
            ("anders1", "rat", q["grund"]),
            ("vertauscht0", "antwort", "ungeduldig"),
            ("frei0", "anderer", "geduldig"),
            ("frei0", "offen", True),
            ("gesehen0", "nachAuswahl", False),
            ("frei1", "ergebnis", "Falsch."),
            ("wahl1", "impuls", q["impuls"]),
            ("wahl1", "erklärung", lambda s: s.replace(q["grund"], "Irrtum.")),
        ):
            with self.subTest(fall=fall, feld=feld):
                self._verwerfe(code, fall, feld, falsch)

    def test_schmales_leerzeichen(self):
        q, d = self.proben["MA.1.B.2.f"]
        self.assertEqual(q["antworten"], ["2\u2009400", "24\u2009000"])
        auswerten(q, d)
        with self.assertRaises(ValueError):
            auswerten(q, _probe(q, "wort"))
        for unvollständig in ("2\u200940", "2\u2009\u2009400", "24\u2009"):
            x = dict(q, antworten=[unvollständig, q["antworten"][1]])
            with self.subTest(antwort=unvollständig), self.assertRaises(ValueError):
                auswerten(x, _probe(x, "zahl"))

    def test_zahlen_brüche_und_zeichen(self):
        for code, fall, feld, fehler in (
            ("MA.3.A.1.f", "frei1", "antwort", "800"),
            ("MA.1.A.2.g", "wahl0", "antwort", "1.99"),
            ("MA.1.A.3.a", "frei0", "antwort", 8),
            ("MA.1.A.3.a", "frei0", "typ", "wort"),
            ("MA.1.A.3.f", "frei0", "begründung", "Deine Eingabe passt zum anderen Vorschlag."),
            ("FS1F.5.E.1.b", "wahl0", "antwort", lambda s: s.translate(str.maketrans("?!", "!?"))),
        ):
            with self.subTest(code=code, feld=feld):
                self._verwerfe(code, fall, feld, fehler)

    def test_bericht_mit_umbruch_und_markierungen(self):
        for code, fall, alt, neu in (
            ("D.2.B.1.d", "wahl0", "\n\n", "\n"),
            ("D.6.A.1.f", "wahl1", "Stuhl.\nIm Regen", "Stuhl. Im Regen"),
            ("D.2.C.1.c", "gesehen0", _EINGABE, ""),
            ("D.2.C.1.c", "gesehen1", _EINGABE, _EINGABE * 2),
            ("D.2.C.1.c", "frei1", "0 von 3.", "0 von 3. " + _EINGABE),
            ("D.2.C.1.c", "wahl0", "weicht ab.", "passt."),
            ("D.2.C.1.c", "wahl0", "Bern ·", "Luzern ·"),
            ("D.2.C.1.c", "wahl0", "Versuch 1", "Versuch 2"),
        ):
            with self.subTest(code=code, fall=fall, alt=alt):
                self._verwerfe(code, fall, "bericht", lambda s: s.replace(alt, neu, 1))

    def test_kennzeichnung_auch_bei_gleichlautendem_bericht(self):
        q, d = self.proben["D.2.C.1.c"]
        for fall, text in (("gesehen0", _SICHTBAR), ("frei0", _VERGLEICH), ("wahl0", q["grund"])):
            with self.subTest(fall=fall):
                falsch = deepcopy(d)
                spur = next(s for s in falsch["spuren"] if s["fall"] == fall)
                for feld in ("bericht", "erklärung"):
                    spur[feld] = spur[feld].replace(text, "")
                with self.assertRaises(ValueError):
                    auswerten(q, falsch)

    def test_schreibvarianten(self):
        q, _ = self.proben["MA.1.A.1.h"]
        gut = _probe(q, "zahl", " Auch möglich · 0,35")
        auswerten(q, gut)
        for feld in ("erklärung", "bericht"):
            gut["spuren"][-1][feld] = gut["spuren"][-1][feld].replace("0,35", "0,350")
        with self.assertRaises(ValueError):
            auswerten(q, gut)
        with self.assertRaises(ValueError):
            auswerten(q, _probe(q, "zahl", " Variante · 0,35"))

    def test_json_zeilen_und_felder(self):
        q, d = self.proben["D.2.C.1.c"]
        q2, d2 = self.proben["MA.1.A.3.a"]
        a, b = _json(d), _json(d2)
        for zeilen in ([a], [a, b, b], [b, a], [a, a], [a, ""],
                       [a.replace('"leer": true', '"leer": true, "leer": true'), b],
                       [a.replace('"fall": "wahl0"', '"fall": "wahl0", "fall": "wahl0"'), b]):
            with self.subTest(anzahl=len(zeilen)), self.assertRaises(ValueError):
                list(vergleichen([q, q2], zeilen))
        for feld in ("rat", "begründung", "antwort", "bericht", "erklärung"):
            falsch = deepcopy(d)
            del falsch["spuren"][0][feld]
            with self.subTest(fehlt=feld), self.assertRaises(ValueError):
                list(vergleichen([q], [_json(falsch)]))


if __name__ == "__main__":
    unittest.main()
