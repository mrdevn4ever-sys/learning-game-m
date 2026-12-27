"""Unabhängige kleine Gegenbeispiele zur Reichweite der Verweise."""
import json
import unittest
from heimregister import bauen
from primarstufen import (bne_und_medien, buchstaben, kontrolliere, laden, quelle,
                          sollwerte, verweise)


class PrimarstufenTest(unittest.TestCase):
    def setUp(self):
        self.daten = json.loads(bauen().split('"""')[1])["daten"]
        self.zeilen = [z for f in ("MA", "D", "BS", "MI", "gestalten", "musik", "NMG", "FS")
                       for z in laden("sport" if f == "BS" else f) if z["kanton"] == "LU"]
        self.index, self.codes = kontrolliere(self.zeilen, "LU", sollwerte("LU"))

    def test_doppelte_und_fehlende_stufe(self):
        z = self.index["MA.1.A.1.a"]
        with self.assertRaisesRegex(ValueError, "Reihenfolge"):
            buchstaben(dict(z, stufen1=["a", "a", "c", "d"]))
        with self.assertRaisesRegex(ValueError, "Doppelte Stufe"):
            kontrolliere(self.zeilen + [z], "LU", sollwerte("LU"))
        with self.assertRaisesRegex(ValueError, "LU MA"):
            kontrolliere(self.zeilen[1:], "LU", sollwerte("LU"))

    def test_orientierung_und_zusammengezogene_straenge(self):
        z = self.index["BG.2.B.1.3b"]
        with self.assertRaisesRegex(ValueError, "orientierung"):
            buchstaben(dict(z, orientierung="z"))
        z["strang"] = "2"
        with self.assertRaisesRegex(ValueError, "Doppelte Stufe"):
            kontrolliere(self.zeilen, "LU", sollwerte("LU"))

    def test_falsches_profil_und_falsche_quelle(self):
        z = self.index["FS1E.1.A.1.a"]
        with self.assertRaisesRegex(ValueError, "Kanton"):
            quelle(dict(z, kanton="BE"))
        with self.assertRaisesRegex(ValueError, "Kanton"):
            quelle(dict(z, url="https://lu.lehrplan.ch.example.org/test.pdf"))
        with self.assertRaisesRegex(ValueError, "Blatt"):
            quelle(dict(z, seiten=[0]))
        with self.assertRaisesRegex(ValueError, "Aufbau"):
            kontrolliere(self.zeilen, "BE", sollwerte("BE"))

    def test_unterricht_ohne_passenden_stufenverweis(self):
        funde, _ = verweise(self.daten, "LU", self.index, self.codes)
        self.assertNotIn("MA.3.A.3.h", funde)
        self.assertEqual(funde["vorgriff"], ["atelier-6-0"])
        self.assertIn("bne-1-teilen-v1", funde["thematisch"])
        for falsch in ("MA.3.A.3.h", "FS1F.1.A.1.a", "MA.1.A.3.z", "BG.2.B.1.b", "NMG.13"):
            with self.subTest(falsch=falsch), self.assertRaisesRegex(ValueError, "Unbekannter Verweis"):
                self.daten["ma-1-doppelt"]["LU"]["code"] = falsch
                verweise(self.daten, "LU", self.index, self.codes)

    def test_querverweise_ohne_falsche_anrechnung(self):
        bne = [z for z in laden("bne_matrix") if z["kanton"] == "LU"]
        mi = [z for z in laden("MI_anwendungen") if z["kanton"] == "LU"]
        _, klassen = verweise(self.daten, "LU", self.index, self.codes)
        bne_und_medien("LU", klassen, self.index, bne, mi)
        with self.assertRaisesRegex(ValueError, "BNE"):
            bne_und_medien("LU", klassen, self.index, bne[:-1], mi)
        mi[0]["verweise"][0] = "MI.1.1.z"
        with self.assertRaisesRegex(ValueError, "Anwendung"):
            bne_und_medien("LU", klassen, self.index, bne, mi)


    def test_aenderung_des_bisherigen_bezugs_und_fremder_zyklus(self):
        from primarstufen import material, teilhandlungen
        beispiele = [z for z in material() if z["kanton"] == "LU"]
        _, klassen = verweise(self.daten, "LU", self.index, self.codes)
        teilhandlungen(beispiele, "LU", klassen, self.index, self.daten)
        eintrag = next(z for z in beispiele if z["id"] == "nmg-1-sinn-v1")
        self.assertEqual(eintrag["stufe"], "NMG.4.1.b")
        with self.assertRaisesRegex(ValueError, "doppelte Teilhandlung"):
            teilhandlungen(beispiele + [eintrag], "LU", klassen, self.index, self.daten)
        for key, wert, meldung in (("vorher", "NMG.9", "Bezug"),
                                   ("grenze", "", "Grenze"),
                                   ("stufe", "NMG.4.1.e", "Zyklus"),
                                   ("stufe", "MA.1.A.1.b", "Bezug"),
                                   ("kanton", "BE", "Fremde")):
            with self.subTest(key=key, wert=wert), self.assertRaisesRegex(ValueError, meldung):
                teilhandlungen([dict(eintrag, **{key: wert})], "LU", klassen, self.index, self.daten)

    def test_summen_reproduzieren_ohne_mehrfachzaehlung(self):
        from primarstufen import ZIEL_SWIFT, bericht
        profile = json.loads(ZIEL_SWIFT.read_text().split('"""')[1])
        text = bericht(profile)
        self.assertIn("| Gesamt | 239 | 298 | 1281 | 77 | 93 | 1111 | 4 |", text)
        self.assertIn("| Gesamt | 239 | 298 | 1281 | 77 | 95 | 1109 | 4 |", text)
        self.assertEqual(len(profile["LU"]["beispiele"]), 113)
        self.assertEqual(len(profile["BE"]["beispiele"]), 115)

    def test_fremdes_fach_und_unpassender_zyklus(self):
        for code, grund in (("FS1E.1.A.1.a", "Fachbezug"), ("MA.1.A.3.g", "Zyklus")):
            with self.subTest(code=code), self.assertRaisesRegex(ValueError, grund):
                self.daten["ma-1-doppelt"]["LU"]["code"] = code
                verweise(self.daten, "LU", self.index, self.codes)

    def test_fremdes_blatt_und_falscher_querverweis(self):
        z = self.index["MA.1.A.1.a"]
        for felder in (dict(seiten=[10000]), dict(url="https://lu.lehrplan.ch/kein.pdf")):
            with self.subTest(felder=felder), self.assertRaisesRegex(ValueError, "Blatt"):
                quelle(dict(z, **felder))
        bne = [z for z in laden("bne_matrix") if z["kanton"] == "LU"]
        _, klassen = verweise(self.daten, "LU", self.index, self.codes)
        for falsch in ("FS1F.5.B.2.b", "FS1F.9.Z.9.x", [1, 7], [3, 2]):
            mi = [z for z in laden("MI_anwendungen") if z["kanton"] == "LU"]
            if isinstance(falsch, list):
                mi[0]["zyklen"] = falsch
            else:
                mi[0]["verweise"][0] = falsch
            with self.subTest(falsch=falsch), self.assertRaisesRegex(ValueError, "Anwendung"):
                bne_und_medien("LU", klassen, self.index, bne, mi)
