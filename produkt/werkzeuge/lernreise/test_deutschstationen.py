"""Offene Struktur- und Bindungsproben für den Deutschkatalog."""
import json
import unittest
from itertools import product
from pathlib import Path
from unittest.mock import patch

import deutschstationen as deutsch


class DeutschstationenTest(unittest.TestCase):
    def eindeutig(self, paare):
        daten = dict(paare)
        self.assertEqual(len(daten), len(paare), "Doppelter JSON-Schlüssel")
        return daten

    def setUp(self):
        self.gruppen = [json.loads(p.read_bytes().decode("utf-8"), object_pairs_hook=self.eindeutig)
                        for p in deutsch.QUELLEN]
        self.stufen = json.loads(deutsch.STUFEN.read_bytes().decode("utf-8"),
                                object_pairs_hook=self.eindeutig)["eintraege"]
        self.erste = self.gruppen[0][0]

    def mit_erster(self, station):
        return [[station, *self.gruppen[0][1:]], *self.gruppen[1:]]

    def abgelehnt(self, **ersatz):
        with self.subTest(ersatz=ersatz), self.assertRaises(ValueError):
            deutsch.prüfen(self.mit_erster(self.erste | ersatz), self.stufen)

    def swift_daten(self, swift):
        anfang = 'static let deutschV1 = #"""\n'
        ende = '\n    """#'
        self.assertEqual(swift.count(anfang), 1)
        self.assertEqual(swift.count(ende), 1)
        roh = swift.split(anfang)[1].split(ende)[0]
        self.assertTrue(all(zeile.startswith("    ") for zeile in roh.split("\n")))
        return json.loads(roh, object_pairs_hook=self.eindeutig)

    def test_umfang_bereiche_und_beide_kantonsprofile(self):
        self.assertEqual(list(map(len, self.gruppen)), [37, 34, 43])
        for gruppe, bereiche in zip(self.gruppen, ("12", "4", "356"), strict=True):
            self.assertEqual({t["code"].split(".")[1] for t in gruppe}, set(bereiche))
        alle = deutsch.prüfen(self.gruppen, self.stufen)
        self.assertEqual(len(alle), 114)
        self.assertEqual(len({t["code"] for t in alle}), 114)
        for klasse in range(1, 7):
            self.assertEqual({t["code"].split(".")[1] for t in alle if t["klasse"] == klasse},
                             set("123456"), klasse)
        for ort in ("LU", "BE"):
            plan = {z["code"]: z for z in self.stufen if z["kanton"] == ort}
            self.assertEqual(len(plan), 28)
            for t in alle:
                code, stufe = t["code"].rsplit(".", 1)
                zyklus = "stufen1" if t["klasse"] <= 2 else "stufen2"
                with self.subTest(ort=ort, code=t["code"]):
                    self.assertIn(stufe, plan[code][zyklus])

    def test_jede_einzelne_luecke_in_den_36_kombinationen_faellt_auf(self):
        # Im gleichen Zyklus verschieben, damit alle Stufen und Anzahlen gültig bleiben.
        for klasse, bereich in product(range(1, 7), "123456"):
            ziel = klasse + 1 if klasse % 2 else klasse - 1
            gruppen = [[t | {"klasse": ziel} if t["klasse"] == klasse and
                        t["code"].startswith(f"D.{bereich}.") else t for t in g] for g in self.gruppen]
            with self.subTest(klasse=klasse, bereich=bereich), self.assertRaisesRegex(ValueError, "Klasse"):
                deutsch.prüfen(gruppen, self.stufen)

    def test_swift_enthaelt_alle_quellen_nach_code_sortiert(self):
        swift = deutsch.ZIEL.read_bytes()
        self.assertEqual(swift, deutsch.erzeugen().encode("utf-8"))
        erwartet = sorted((t for g in self.gruppen for t in g), key=lambda t: t["code"])
        self.assertEqual(self.swift_daten(swift.decode("utf-8")), erwartet)

    def test_echte_mehrzeiler_und_leerzeilen_aus_swift(self):
        daten = self.swift_daten(deutsch.ZIEL.read_bytes().decode("utf-8"))
        for feld in ("impuls", "beispiel", "frage", "wechsel", "pruefen"):
            with self.subTest(feld=feld):
                self.assertTrue(any("\n" in t[feld] for t in daten))
        self.assertTrue(any("\n\n" in t["impuls"] for t in daten))
        self.assertTrue(any(all("\n" in a for a in t["antworten"]) for t in daten))
        for t in daten:
            for text in [x for x in t.values() if isinstance(x, str)] + t["antworten"]:
                self.assertNotIn(r"\n", text, t["code"])

    def test_vertauschte_gueltige_schluessel_veralten_die_bindung(self):
        # Die Anzahl der richtigen Antworten je Position bleibt gleich.
        original = deutsch.ZIEL.read_bytes()
        for i, gruppe in enumerate(self.gruppen):
            links, rechts = (next(t for t in gruppe if t["richtig"] == n) for n in (0, 1))
            tausch = {links["code"]: rechts["richtig"], rechts["code"]: links["richtig"]}
            gruppen = self.gruppen.copy()
            gruppen[i] = [t | {"richtig": tausch[t["code"]]} if t["code"] in tausch else t for t in gruppe]
            quellen = dict(zip(deutsch.QUELLEN, gruppen, strict=True))
            quellen[deutsch.STUFEN] = {"eintraege": self.stufen}
            with self.subTest(quelle=deutsch.QUELLEN[i]), patch.object(deutsch, "laden", side_effect=quellen.__getitem__):
                swift = deutsch.erzeugen()
                self.assertNotEqual(swift.encode("utf-8"), original)
                erwartet = sorted((t for g in gruppen for t in g), key=lambda t: t["code"])
                self.assertEqual(self.swift_daten(swift), erwartet)

    def test_fehlende_zusaetzliche_und_vertauschte_stationen(self):
        a, b, c = self.gruppen
        for gruppen in ([a, b], [a[:-1], b, c], [a, b, c + c[:1]], [a, b[:-1], c + b[-1:]]):
            with self.subTest(umfang=list(map(len, gruppen))), self.assertRaisesRegex(ValueError, "Umfang"):
                deutsch.prüfen(gruppen, self.stufen)
        a[0], b[0] = b[0], a[0]
        with self.assertRaisesRegex(ValueError, "Bereich"):
            deutsch.prüfen(self.gruppen, self.stufen)

    def test_kantonsquelle_ausgabe_und_einzelne_fundseite(self):
        for ort in ("LU", "BE"):
            z = next(s for s in self.stufen if s["kanton"] == ort and s["code"] == "D.1.A.1")
            andere = next(s for s in self.stufen if s["kanton"] != ort and s["code"] == z["code"])
            rest = [s for s in self.stufen if s is not z]
            for ersatz in ([], [z, z], [z | {"code": "D.1.B.1"}], [z | {"url": andere["url"]}],
                           [z | {"ausgabe": andere["ausgabe"]}], [z | {"seiten": [20]}],
                           [z | {"seiten": [19, 20]}]):
                with self.subTest(ort=ort, ersatz=ersatz), self.assertRaises(ValueError):
                    deutsch.prüfen(self.gruppen, rest + ersatz)

    def test_stufen_je_kanton_und_zyklus(self):
        for ort in ("LU", "BE"):
            # e kommt in beiden Zyklen vor. Die Station der 3. Klasse braucht sie im zweiten.
            for feld, stufe in (("stufen1", "a"), ("stufen2", "e")):
                stufen = [z | {feld: [s for s in z[feld] if s != stufe]}
                          if z["kanton"] == ort and z["code"] == "D.1.A.1" else z for z in self.stufen]
                with self.subTest(ort=ort, stufe=stufe), self.assertRaisesRegex(ValueError, ort):
                    deutsch.prüfen(self.gruppen, stufen)
        self.abgelehnt(code="D.1.A.1.z")
        self.abgelehnt(klasse=3)
        for klasse in (0, 7, True, 1.0, "1", None):
            self.abgelehnt(klasse=klasse)

    def test_pflichtfelder_und_antwortform(self):
        for feld in self.erste:
            ohne = self.erste.copy()
            del ohne[feld]
            with self.subTest(fehlt=feld), self.assertRaisesRegex(ValueError, "Felder"):
                deutsch.prüfen(self.mit_erster(ohne), self.stufen)
        self.abgelehnt(zusatz="Unerwartet")
        self.abgelehnt(code=None)
        for index in (-1, 2, False, True, 0.0, "1", None):
            self.abgelehnt(richtig=index)
        for paar in (None, "ab", [], ["A"], ["A", "B", "C"], [1, "B"], ["A", ""],
                     ["Ä", "A\u0308"], ["A", "A"], ["1'000", "−2,5"]):
            self.abgelehnt(antworten=paar)

    def test_ungueltiges_utf8_in_jeder_quelle(self):
        lesen = Path.read_bytes
        for quelle in [*deutsch.QUELLEN, deutsch.STUFEN]:
            def defekt(pfad):
                return b'["\xff"]' if pfad == quelle else lesen(pfad)

            with self.subTest(quelle=quelle), patch.object(Path, "read_bytes", defekt):
                with self.assertRaises(UnicodeDecodeError):
                    deutsch.erzeugen()

    def test_zeichenzahl_und_utf8_bytegrenze(self):
        grenze = self.erste | {"impuls": "ü" * 850, "antworten": ["ä" * 300, "A"]}
        self.assertIn(grenze, deutsch.prüfen(self.mit_erster(grenze), self.stufen))
        self.abgelehnt(impuls="ü" * 851)
        self.abgelehnt(antworten=["ä" * 300 + "A", "B"])
        self.abgelehnt(antworten=["A", "ü" * 300 + "B"])

    def test_umbrueche_nur_in_erlaubten_feldern(self):
        for feld in ("titel", "ziel", "wissen", "auftrag", "tipp", "schritt", "warum", "grenze"):
            self.abgelehnt(**{feld: "Oben\nUnten"})
        # Identischer Wortlaut darf die Erlaubnis des Impulses nicht übertragen.
        self.abgelehnt(impuls="Oben\nUnten", grenze="Oben\nUnten")
        self.abgelehnt(antworten=["A\nB", "C"], tipp="A\nB")
        for text in (None, "", " Anfang", "Ende ", "A\r\nB", "A\tB", "A\u200bB", "gro\u00df",
                     "https://example.org", '"""', "A;B", r"\#(1)"):
            self.abgelehnt(impuls=text)

    def test_doppelte_inhalte_und_kopierte_hilfen(self):
        andere = self.gruppen[0][1]
        for feld in ("code", "titel", "impuls", "frage", "auftrag", "wechsel"):
            self.abgelehnt(**{feld: andere[feld]})
        self.abgelehnt(impuls=andere["frage"].upper().replace(" ", "  "))
        self.abgelehnt(wechsel=self.erste["auftrag"])
        for feld in ("tipp", "schritt", "beispiel", "warum", "pruefen"):
            self.abgelehnt(**{feld: self.erste["wissen"].upper()})


if __name__ == "__main__":
    unittest.main()
