"""Unabhängige kleine Beispiele ohne Checkout des Produktzweigs."""
from contextlib import redirect_stderr, redirect_stdout
from io import StringIO
from unittest.mock import patch
import unittest
from pathlib import Path
from tempfile import TemporaryDirectory

import lesestimmen as l


TEST = '''
    private func alleSprachlektionenUndNurDieGeoeffnetenHilfen(_ fach: Reisefach) {
        let texte = [l.wissen, l.beispiel, l.versuchen, l.tipp, l.schritt, l.lösung, l.anwenden, l.vergleich]
        let farbe = liste.first { $0.id == "englisch-3-farbe-v1" }
        let menge = liste.first { $0.id == "franzoesisch-5-menge-v1" }
        let zahlen = ["«Six»"]
        #expect(zitate(farbe?.beispiel ?? "") == ["«Blue»"])
        #expect(zitate(menge?.wissen ?? "") == zahlen)
        #expect(zitate(menge?.beispiel ?? "") == ["«Sacs»"])
        let soll = fach == .englisch ? [24, 24, 24, 24, 24, 24, 24, 24] : [24, 24, 24, 24, 24, 24, 24, 24]
    }
    private func modulfragen() {
        let soll = fach == .englisch ? [1] : [2]
    }
'''


class Lesestimmen(unittest.TestCase):
    def setUp(self):
        self.daten = {}
        for fach in l.SPRACHEN:
            for i in range(24):
                key = f"{fach}-3-{i}-v1"
                self.daten[key] = [f"«Wort {i} {j}» ist «deutsch»." for j in range(8)]
        farbe = self.daten["englisch-3-farbe-v1"] = self.daten.pop("englisch-3-0-v1")
        farbe[1] = "«Blue»"
        menge = self.daten["franzoesisch-5-menge-v1"] = self.daten.pop("franzoesisch-3-0-v1")
        menge[:2] = ["«Six»", "«Sacs»"]
        self.belege = l.auswertung(self.daten, {"deutsch"})[1]

    def probe(self, test=TEST):
        with patch.object(l, "BELEGE", self.belege):
            l.vergleichen(test, *l.auswertung(self.daten, {"deutsch"}))

    def test_alle_sechzehn_sollwerte_getrennt(self):
        self.probe()
        for i in range(16):
            with self.subTest(i=i):
                teile = TEST.split("24")
                alt = "24".join(teile[:i+1]) + "23" + "24".join(teile[i+1:])
                with self.assertRaisesRegex(ValueError, l.SPRACHEN[i//8] + "." + l.FELDER[i%8]):
                    self.probe(alt)

    def test_tausch_im_zusatz_trotz_gleicher_anzahl(self):
        a, b = (self.daten[f"franzoesisch-3-{i}-v1"] for i in (11, 23))
        a[7], b[7] = b[7], a[7]
        with self.assertRaisesRegex(ValueError, "franzoesisch.vergleich"):
            self.probe()

    def test_reihenfolge_und_einzelvorgabe(self):
        for vorher, nachher in [("l.tipp, l.schritt", "l.schritt, l.tipp"),
                                 ("«Six»", "«Sept»"), ("«Blue»", "«Red»")]:
            with self.subTest(vorher=vorher), self.assertRaises(ValueError):
                self.probe(TEST.replace(vorher, nachher))

    def test_deutsch_und_verbundene_ausdruecke(self):
        self.assertEqual(l.fremdtexte("«A» – «B» sagt «Zug».", {"Zug"}), ["«A» – «B»"])
        self.assertEqual(l.fremdtexte("«…» und «!»", set()), [])
        self.assertEqual(l.fremdtexte("«…» – «!»", set()), [])
        self.assertEqual(l.fremdtexte("«…» und «A»", set()), ["«A»"])
        for text in ("«A» und «B", "«A «B»»"):
            self.assertEqual(l.fremdtexte(text, set()), [])

    def test_zusatz_und_aktive_ersetzung(self):
        werte = ", ".join(f'{name}: "neu"' for name in l.FELDER)
        quellen = {
            "Lernmaterial": "(LerntexteSprachen.zeilen, false), (LerntexteZusatzSprache.zeilen, true)",
            "LerntexteSprachen": "englisch-3-a-v1|3|Titel" + "|alt" * 8,
            "LerntexteZusatzSprache": "franzoesisch-4-b-zusatz|4|Titel" + "|extra" * 8,
            "Fachaufgaben": 'Paar(vorgänger: "englisch-3-a-v1", lektion: Lernlektion('
                            'id: "englisch-3-a-v2", ' + werte + "))",
        }
        self.assertEqual(l.aktiv(quellen.__getitem__), {
            "englisch-3-a-v2": ["neu"] * 8, "franzoesisch-4-b-zusatz": ["extra"] * 8})

    def test_feste_kennung_laesst_keine_ersatzdatei_zu(self):
        for stand, test in (("HEAD", None), ("a" * 39, None), ("0" * 40, Path("Kopie.swift"))):
            with self.subTest(stand=stand), self.assertRaises(ValueError):
                l.prüfen(Path("."), test, stand=stand)

    def test_fehlender_commit_liest_keine_lokale_ersatzdatei(self):
        with TemporaryDirectory() as ort, self.assertRaisesRegex(ValueError, "Sprachquelle fehlt"):
            l.prüfen(Path(ort), stand="a" * 40)

    def test_einzelprobe_verwendet_den_stand_des_paketlaufs(self):
        import einzelprobe
        import buendeln as b
        import yaml
        from test_buendeln import P, beispiel, eingabe
        daten = b.lesen(beispiel(b.KERN))
        daten["jobs"] = {"inventar": daten["jobs"]["inventar"]}
        roh = eingabe(yaml.safe_dump(daten, sort_keys=False).encode())
        alt = [beispiel(b.LERNPLAN)]
        with patch.object(l, "prüfen") as geprüft:
            self.assertEqual(einzelprobe.pruefen(*roh, [], alt, sprachquelle=Path(".")), P)
            geprüft.assert_called_once_with(Path("."), stand=P)
            geprüft.side_effect = ValueError("Veralteter Sollwert")
            with self.assertRaisesRegex(ValueError, "Sollwert"):
                einzelprobe.pruefen(*roh, [], alt, sprachquelle=Path("."))

    def test_fehler_ohne_quelltext(self):
        aus, fehler = StringIO(), StringIO()
        with patch.object(l, "prüfen", side_effect=OSError("privat")), redirect_stdout(aus), redirect_stderr(fehler):
            self.assertEqual(l.main(["."]), 1)
        self.assertEqual(aus.getvalue(), "")
        self.assertEqual(fehler.getvalue(), "Lesestimmen · Quelle oder Testvorgabe nicht lesbar\n")


if __name__ == "__main__":
    unittest.main()
