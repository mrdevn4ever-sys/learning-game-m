"""Abgleich der freiwilligen Rückfragen mit den Kurzaufgaben und ihren Zweitwahlen."""
import json
import unittest
from unittest.mock import Mock

from klaerungen import BASIS, DATEI, QUELLE, ZWEIT, laden, prüfen, quelle, text


class KlaerungenTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.daten = laden(QUELLE)
        cls.gegen = laden(ZWEIT)
        cls.bezug = laden(BASIS / "freifragen-v1.json")

    def test_swift_fassung_und_beide_antwortpositionen(self):
        daten = prüfen(self.daten, self.gegen, self.bezug)
        self.assertEqual(DATEI.read_bytes(), quelle(daten).encode())
        eingebettet = DATEI.read_text(encoding="utf-8").split('#"""', 1)[1].split('"""#', 1)[0]
        self.assertEqual(json.loads(eingebettet), self.daten)
        self.assertEqual(len({z["ziel"] for z in daten}), 147)
        self.assertEqual([z["ziel"] for z in daten], [k["abschnitt"] for k in self.bezug])
        fragen = [f for z in daten for f in z["fragen"]]
        self.assertEqual(len({f[0] for f in fragen}), 294)
        self.assertEqual(len({f[3] for f in fragen}), 294)
        self.assertTrue({f[0] for f in fragen}.isdisjoint(k["frage"] for k in self.bezug))
        for frage, antwort in zip(fragen, self.gegen, strict=True):
            self.assertEqual(frage[0], antwort["frage"])
            self.assertCountEqual(frage[1:3], antwort["optionen"])
            self.assertEqual(frage[1], antwort["wahl"])
        self.assertEqual({a["optionen"].index(a["wahl"]) for a in self.gegen}, {0, 1})
        getauscht = [dict(a, optionen=a["optionen"][::-1]) for a in self.gegen]
        self.assertEqual(prüfen(self.daten, getauscht, self.bezug), self.daten)

    def gruppen(self):
        # Den betroffenen Abschnitt zusammen mit beiden Gegenproben nach vorne
        # holen. Der vollständige Katalog bleibt bei jeder Änderung erhalten.
        for i in range(147):
            yield (self.daten[i:] + self.daten[:i],
                   self.gegen[2*i:] + self.gegen[:2*i],
                   self.bezug[i:] + self.bezug[:i])

    def test_alle_zuordnungen_und_paare(self):
        for daten, gegen, bezug in self.gruppen():
            z = daten[0]
            a, b = z["fragen"]
            for fall, geändert, meldung in [
                ("fremdes Ziel", dict(z, ziel=daten[1]["ziel"]), "Zuordnung"),
                ("fehlende Kennung", {"fragen": [a, b]}, "Zuordnung"),
                ("fremdes Feld", dict(z, korrekt=True), "Zuordnung"),
                ("Auftrag fehlt", dict(z, fragen=[b]), "Paar"),
                ("Grundlage fehlt", dict(z, fragen=[a]), "Paar"),
                ("zusätzliche Aufgabe", dict(z, fragen=[a, b, a]), "Paar"),
                ("Reihenfolge", dict(z, fragen=[b, a]), "Zweitantwort"),
                ("gleicher Auftrag", dict(z, fragen=[a, a]), "Frage"),
                ("gleiche Erklärung", dict(z, fragen=[a, b[:3] + [a[3]]]), "Erklärung"),
            ]:
                with self.subTest(ziel=z["ziel"], fall=fall):
                    with self.assertRaisesRegex(ValueError, meldung):
                        prüfen([geändert] + daten[1:], gegen, bezug)

    def test_jeder_schluessel_und_jede_einzelne_zweitwahl(self):
        for daten, gegen, bezug in self.gruppen():
            z = daten[0]
            for j, a in enumerate(z["fragen"]):
                frage, richtig, falsch, grund = a
                b = gegen[j]
                for fall, geändert, prüfung in [
                    ("Schlüssel", [frage, falsch, richtig, grund], b),
                    ("Zweitwahl", a, dict(b, wahl=falsch)),
                    ("fremde Frage", a, dict(b, frage=gegen[1-j]["frage"])),
                    ("doppelte Wahl", a, dict(b, optionen=[richtig, richtig])),
                    ("fehlende Wahl", a, dict(b, optionen=[richtig])),
                    ("Zusatzfeld", a, dict(b, richtig=richtig)),
                    ("kein Schlüssel", a, {"frage": frage, "optionen": b["optionen"]}),
                ]:
                    fragen = z["fragen"].copy()
                    fragen[j] = geändert
                    varianten = gegen.copy()
                    varianten[j] = prüfung
                    with self.subTest(ziel=z["ziel"], art=j, fall=fall):
                        with self.assertRaisesRegex(ValueError, "Zweitantwort"):
                            prüfen([dict(z, fragen=fragen)] + daten[1:], varianten, bezug)

    def test_feldgrenzen_aller_rueckfragen(self):
        for daten, gegen, bezug in self.gruppen():
            z = daten[0]
            for j, a in enumerate(z["fragen"]):
                frage, richtig, falsch, grund = a
                for fall, geändert, meldung in [
                    ("Feld fehlt", a[:-1], "Felder"),
                    ("Zusatzfeld", a + ["weiter"], "Felder"),
                    ("Hauptfrage", [bezug[0]["frage"], *a[1:]], "Frage"),
                    ("ohne Fragezeichen", [frage[:-1] + ".", *a[1:]], "Frage"),
                    ("kurze Frage", ["x" * 13 + "?", *a[1:]], "Frage"),
                    ("lange Frage", ["x" * 160 + "?", *a[1:]], "Frage"),
                    ("gleiche Optionen", [frage, "Test", "TEST", grund], "Optionen"),
                    ("leere Lösung", [frage, "", falsch, grund], "Optionen"),
                    ("leerer Ablenker", [frage, richtig, "", grund], "Optionen"),
                    ("lange Lösung", [frage, "x" * 63, falsch, grund], "Optionen"),
                    ("langer Ablenker", [frage, richtig, "x" * 63, grund], "Optionen"),
                    ("kurzer Grund", [*a[:3], "x" * 14], "Erklärung"),
                    ("langer Grund", [*a[:3], "x" * 171], "Erklärung"),
                ]:
                    fragen = z["fragen"].copy()
                    fragen[j] = geändert
                    with self.subTest(ziel=z["ziel"], art=j, fall=fall):
                        with self.assertRaisesRegex(ValueError, meldung):
                            prüfen([dict(z, fragen=fragen)] + daten[1:], gegen, bezug)

    def test_erlaubte_grenzen_und_ungueltige_zeichen(self):
        for unten, oben in [(15, 160), (1, 62), (15, 170)]:
            for länge in (unten, oben):
                self.assertTrue(text("x" * länge, unten, oben))
        for zeichen in ('"""', "|", ":", ";", "\\", "://", "@", "ß", "\t", "\n"):
            with self.subTest(zeichen=zeichen):
                self.assertFalse(text("Wort" + zeichen + "Wort", 1, 62))
        for wert in (None, False, 42, [], " Test", "Test "):
            with self.subTest(wert=wert):
                self.assertFalse(text(wert, 1, 62))

    def test_doppelte_json_schluessel(self):
        pfad = Mock()
        pfad.read_bytes.return_value = b'[{"ziel":"A","ziel":"B"}]'
        with self.assertRaisesRegex(ValueError, "Doppelter JSON-Schlüssel"):
            laden(pfad)

    def test_unvollstaendige_und_zu_grosse_kataloge(self):
        for n in (146, 148):
            for feld in ("daten", "bezug"):
                with self.subTest(feld=feld, n=n):
                    parameter = dict(daten=self.daten, gegen=self.gegen, bezug=self.bezug)
                    parameter[feld] = (parameter[feld] * 2)[:n]
                    with self.assertRaisesRegex(ValueError, "147 Kurzaufgaben"):
                        prüfen(**parameter)
        for n in (293, 295):
            with self.subTest(n=n), self.assertRaisesRegex(ValueError, "294 Antworten"):
                prüfen(self.daten, (self.gegen * 2)[:n], self.bezug)
