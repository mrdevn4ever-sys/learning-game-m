"""Offene Gegenproben für die Quellen und den eingebetteten Stationskatalog."""
import json
import unittest
from decimal import Decimal
from unittest.mock import patch

import lernstationen as stationen


class LernstationenTest(unittest.TestCase):
    def setUp(self):
        self.gruppen = [json.loads(p.read_bytes(), object_pairs_hook=self.eindeutig)
                        for p in stationen.QUELLEN]
        self.stufen = json.loads(stationen.STUFEN.read_bytes())["eintraege"]
        self.erste = self.gruppen[0][0]

    def eindeutig(self, paare):
        daten = dict(paare)
        self.assertEqual(len(daten), len(paare), "Doppelter JSON-Schlüssel")
        return daten

    def mit_erster(self, station):
        return [[station, *self.gruppen[0][1:]], *self.gruppen[1:]]

    def abgelehnt(self, **ersatz):
        with self.subTest(ersatz=ersatz), self.assertRaises(ValueError):
            stationen.prüfen(self.mit_erster(self.erste | ersatz), self.stufen)

    def test_umfang_und_stufen_je_kanton(self):
        self.assertEqual([len(g) for g in self.gruppen], [51, 53, 40])
        for i, gruppe in enumerate(self.gruppen, start=1):
            self.assertTrue(all(a["code"].startswith(f"MA.{i}.") for a in gruppe))
            self.assertEqual({a["klasse"] for a in gruppe}, set(range(1, 7)))
        alle = stationen.prüfen(self.gruppen, self.stufen)
        self.assertEqual(len(alle), 144)
        self.assertEqual(len({a["code"] for a in alle}), 144)
        for ort in ("LU", "BE"):
            plan = {z["code"]: z for z in self.stufen if z["kanton"] == ort}
            self.assertEqual(len(plan), 26)
            self.assertEqual({a["code"][:-2] for a in alle}, set(plan))
            for a in alle:
                code, stufe = a["code"].rsplit(".", 1)
                zyklus = "stufen1" if a["klasse"] <= 2 else "stufen2"
                with self.subTest(kanton=ort, code=a["code"]):
                    self.assertIn(stufe, plan[code][zyklus])

    def swift_daten(self, swift):
        roh = swift.split('static let mathematikV1 = #"""', 1)[1].split('"""#', 1)[0]
        return json.loads(roh, object_pairs_hook=self.eindeutig)

    def test_swift_bindet_jede_station_in_quellreihenfolge(self):
        swift = stationen.ZIEL.read_bytes()
        self.assertEqual(swift, stationen.erzeugen().encode("utf-8"))
        self.assertEqual(self.swift_daten(swift.decode("utf-8")), [a for g in self.gruppen for a in g])

    def test_geaenderter_schluessel_oder_inhalt_veraltet_swift(self):
        # Auch formal gültige Änderungen müssen den Bytevergleich scheitern lassen.
        original = stationen.ZIEL.read_bytes()
        for ersatz in ({"richtig": 1 - self.erste["richtig"]},
                       {"antworten": self.erste["antworten"][::-1]}, {"tipp": "Zähle noch einmal."}):
            gruppen = self.mit_erster(self.erste | ersatz)
            quellen = dict(zip(stationen.QUELLEN, gruppen, strict=True))
            quellen[stationen.STUFEN] = {"eintraege": self.stufen}
            with self.subTest(ersatz=ersatz), patch.object(stationen, "laden", side_effect=quellen.__getitem__):
                swift = stationen.erzeugen()
                self.assertNotEqual(swift.encode("utf-8"), original)
                self.assertEqual(self.swift_daten(swift), [a for g in gruppen for a in g])

    def test_fehlende_zusaetzliche_oder_vertauschte_stationen(self):
        zahlen, formen, daten = self.gruppen
        for gruppen in ([zahlen[:-1], formen, daten], [zahlen, formen, daten + daten[:1]],
                        [zahlen, formen[:-1], daten + formen[-1:]], [zahlen, formen]):
            with self.subTest(umfang=list(map(len, gruppen))), self.assertRaisesRegex(ValueError, "Anzahl"):
                stationen.prüfen(gruppen, self.stufen)
        # Vollständiger Bestand mit korrekten Anzahlen, aber im falschen Bereich.
        zahlen[0], formen[0] = formen[0], zahlen[0]
        with self.assertRaises(ValueError):
            stationen.prüfen(self.gruppen, self.stufen)

    def test_quellenbindung_und_eindeutige_aufbauten(self):
        for ort in ("LU", "BE"):
            z = next(s for s in self.stufen if s["kanton"] == ort and s["code"] == "MA.1.A.1")
            übrige = [s for s in self.stufen if s is not z]
            for ersatz in ([], [z, z], [z | {"url": "https://example.org/"}],
                           [z | {"ausgabe": "2016-01-01"}], [z | {"seiten": [13]}]):
                with self.subTest(kanton=ort, ersatz=ersatz), self.assertRaises(ValueError):
                    stationen.prüfen(self.gruppen, übrige + ersatz)

    def test_stufe_muss_in_beiden_kantonen_im_passenden_zyklus_liegen(self):
        for ort in ("LU", "BE"):
            for zyklus, stufe in (("stufen1", "b"), ("stufen2", "e")):
                stufen = [z | {zyklus: [s for s in z[zyklus] if s != stufe]}
                          if z["kanton"] == ort and z["code"] == "MA.1.A.1" else z
                          for z in self.stufen]
                with self.subTest(ort=ort, stufe=stufe), self.assertRaisesRegex(ValueError, ort):
                    stationen.prüfen(self.gruppen, stufen)
        self.abgelehnt(code="MA.1.A.1.z")
        self.abgelehnt(klasse=3)  # MA.1.A.1.b gilt ausschliesslich in Zyklus 1.
        for klasse in (0, 7, True, 1.0, "1"):
            self.abgelehnt(klasse=klasse)

    def test_pflichtfelder_und_antwortschluessel(self):
        for feld in sorted(self.erste):
            ohne_feld = self.erste.copy()
            del ohne_feld[feld]
            with self.subTest(fehlt=feld), self.assertRaises(ValueError):
                stationen.prüfen(self.mit_erster(ohne_feld), self.stufen)
        self.abgelehnt(zusatz="Fremdes Feld")
        self.abgelehnt(code=None)
        for index in (-1, 2, False, True, 0.0, "1", None):
            self.abgelehnt(richtig=index)
        for auswahl in (None, "ab", [], ["A"], ["A", "B", "C"], [1, "B"], ["A", ""]):
            self.abgelehnt(antworten=auswahl)

    def test_gleichwertige_antworten(self):
        for paar in (["Kreis", "KREIS"], ["Ä", "A\u0308"], ["0", "−0,00"],
                     ["-01.2", "−1,200000"], ["1'000", "1000"], ["+1’000.50", "1000,5"]):
            self.abgelehnt(antworten=paar)
        for trennzeichen in (" ", "\u00a0", "\u202f", "\u2009"):
            self.abgelehnt(antworten=[f"1{trennzeichen}250", "1250"])

    def test_zahlengrenzen_und_unvollstaendige_schreibweisen(self):
        self.assertEqual(stationen.wert("−999'999'999'999,999999"), Decimal("-999999999999.999999"))
        self.assertNotEqual(stationen.wert("1.000001"), stationen.wert("1"))
        for text in ("1'00", "1'000 000", "1'000.5 Fr.", "1.0000001", "1234567890123", "1,"):
            with self.subTest(text=text):
                self.assertIsInstance(stationen.wert(text), str)

    def test_textgrenzen_und_lesbare_antworten(self):
        grenze = self.erste | {"ziel": "a" * 720, "antworten": ["ä" * 300, "B"]}
        self.assertEqual(stationen.prüfen(self.mit_erster(grenze), self.stufen)[0], grenze)
        self.abgelehnt(antworten=["A", "ä" * 300 + "b"])
        for text in (None, "", " ", " Anfang", "Ende ", "a" * 721, "A\nB", "A\u200bB",
                     "gro\u00df", "https://example.org", '"""', "A;B", r"\#(1)"):
            self.abgelehnt(grenze=text)

    def test_doppelte_inhalte_und_kopierte_hilfen(self):
        andere = self.gruppen[0][1]
        for feld in ("code", "titel", "frage", "auftrag", "wechsel"):
            self.abgelehnt(**{feld: andere[feld]})
        self.abgelehnt(titel=andere["frage"].upper().replace(" ", "  "))
        self.abgelehnt(wechsel=self.erste["auftrag"])
        for feld in ("tipp", "schritt", "beispiel", "warum", "pruefen"):
            self.abgelehnt(**{feld: self.erste["wissen"].upper()})


if __name__ == "__main__":
    unittest.main()
