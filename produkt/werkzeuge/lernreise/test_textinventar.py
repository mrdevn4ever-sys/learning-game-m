"""Gegenproben zum offenen Textinventar. Keine Geräteaussagen."""
import json
from pathlib import Path
import unittest

import textinventar as ti


ROOT = Path(__file__).resolve().parents[3]


def laden(pfad):
    return json.loads((ROOT / pfad).read_bytes(), object_pairs_hook=ti.eindeutig)


class TextinventarTests(unittest.TestCase):
    def test_zeiger_mit_sonderzeichen_und_gleichen_werten(self):
        obj = {"a/b": {"~1": ["x", "x", None, "", "   ", 0]}, "z": " x "}
        self.assertEqual(list(ti.texte(obj)),
                         [("/a~1b/~01/0", "x"), ("/a~1b/~01/1", "x"), ("/z", " x ")])

    def test_doppelte_json_schluessel_ablehnen(self):
        with self.assertRaises(ValueError):
            json.loads('{"a":1,"a":2}', object_pairs_hook=ti.eindeutig)

    def test_offen_ohne_pruefung_erzwingen(self):
        regel = laden(ti.REGEL)
        b = ti.offen("a" * 40, "2026-12-28T10:00:00Z", "beispiel.json#/0", "grün")
        ti.prüfe_offen(b, regel)
        for teil in ({"ergebnis": "passed"}, {"verfahren": "regeltest"}, {"claim": "   "},
                     {"herkunft": b["herkunft"] | {"zeitpunkt": "2026-12-28"}},
                     {"geltungsbereich": b["geltungsbereich"] | {"population": "synthetisch"}},
                     {"geltungsbereich": b["geltungsbereich"] | {"kandidat": "a" * 7}}):
            with self.subTest(teil=teil), self.assertRaises(ValueError):
                ti.prüfe_offen(b | teil, regel)

    def test_zeilenkommentar_und_andere_swift_begrenzer(self):
        quelle = ('    // let a = #"""[2]"""#\n'
                  '    static let b = ##"""[3]"""##\n'
                  '    static let c = #"""\n[4]\n"""#\n')
        self.assertEqual(ti.blöcke(quelle), ["\n[4]\n"])

    def test_gleicher_text_ist_keine_zuordnung(self):
        a, b = {"id": 1, "wort": "grün"}, {"id": 2, "wort": "grün"}
        reg = {("eintrag", ti.signatur(a)): ["Wort.swift#0/0"]}
        with self.assertRaises(ValueError):
            ti.reihenbezug("probe.json", [a, b], reg)
        with self.assertRaises(ValueError):
            ti.reihenbezug("probe.json", [a, a], reg)
        reg[("eintrag", ti.signatur(a))].append("Andere.swift#1/2")
        with self.assertRaises(ValueError):
            ti.reihenbezug("probe.json", [a], reg)

    def test_karten_mit_vertauschter_loesung_oder_hilfe(self):
        quelle = (ROOT / ti.PAKET / "ReiseKarten.swift").read_text(encoding="utf-8")
        k = laden(ti.KATALOG + "karten-v1.json")["karten"]
        self.assertEqual(ti.karten(quelle, k), 168)
        for wechsel in ({"richtig": (k[0]["richtig"] + 1) % len(k[0]["antworten"])},
                        {"tipp": k[1]["tipp"]}, {"richtigeWahl": ""}, {"id": k[1]["id"]}):
            with self.subTest(wechsel=wechsel), self.assertRaises(ValueError):
                ti.karten(quelle, [k[0] | wechsel, *k[1:]])

    def test_mathematik_quellen_stimmen_und_sind_nicht_austauschbar(self):
        name = "mathe-v1.json"
        daten = laden(ti.KATALOG + name)

        def lesen(pfad):
            return (ROOT / pfad).read_bytes().replace(b"\r\n", b"\n")

        self.assertEqual(ti.bindung(name, daten, [], {}, lesen)[0]["art"], "quellhash")
        for feld in ("generator", "leitfall"):
            mit_fehler = daten["produkt"] | {feld + "Sha256": "0" * 64}
            with self.subTest(feld=feld), self.assertRaises(ValueError):
                ti.bindung(name, {"produkt": mit_fehler}, [], {}, lesen)


if __name__ == "__main__":
    unittest.main()
