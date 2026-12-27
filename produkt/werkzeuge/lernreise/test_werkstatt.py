"""Gegenproben zu Forscherfällen und Sprachmittlung."""
from copy import deepcopy
import unittest

from werkstatt import INHALT, forschen, index, lade, sprache


class WerkstattTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.stufen = index()
        cls.fälle = lade(INHALT / "forschen-v1.json")["familien"]
        cls.post = lade(INHALT / "sprachmittlung-v1.json")["familien"]

    def test_unveraenderte_inhalte(self):
        forschen(self.fälle, self.stufen)
        sprache(self.post, self.stufen)

    def test_doppelter_und_fehlender_fall(self):
        with self.assertRaisesRegex(ValueError, "Doppelter Eintrag id"):
            forschen(self.fälle + self.fälle[:1], self.stufen)
        with self.assertRaisesRegex(ValueError, "pro Klasse"):
            forschen(self.fälle[:-1], self.stufen)

    def test_falsche_fachangabe_und_zyklus(self):
        for code, grund in (("NMG.1.3.a", "Fremdes Fach"), ("D.6.A.2.g", "Zyklus"),
                            ("D.6.A.2.z", "Stufe")):
            with self.subTest(code=code), self.assertRaisesRegex(ValueError, grund):
                forschen([dict(self.fälle[0], code=code)] + self.fälle[1:], self.stufen)
        for ort in ("LU", "BE"):
            stufen = {k: dict(v) for k, v in self.stufen.items()}
            del stufen[ort][self.fälle[0]["code"]]
            with self.subTest(ort=ort), self.assertRaisesRegex(ValueError, ort):
                forschen(self.fälle, stufen)

    def test_vorgriff_und_nmg_bereiche(self):
        fälle = deepcopy(self.fälle)
        next(z for z in fälle if z["code"] == "MI.2.2.c")["grenze"] = "Eine Auswahl."
        with self.assertRaisesRegex(ValueError, "Vorgriff"):
            forschen(fälle, self.stufen)
        fälle = deepcopy(self.fälle)
        next(z for z in fälle if z["code"] == "NMG.1.3.a")["code"] = "NMG.7.3.c"
        with self.assertRaisesRegex(ValueError, "NMG-Bereiche"):
            forschen(fälle, self.stufen)

    def test_mehrdeutige_optionen_und_ungueltige_auswahl(self):
        for k in ("vermutungen", "gruende", "folgeideen"):
            for werte in (["A", "B", "a"], ["A", "B"], ["", "B", "C"]):
                with self.subTest(feld=k, werte=werte), self.assertRaisesRegex(ValueError, "Optionen"):
                    forschen([dict(self.fälle[0], **{k: werte})] + self.fälle[1:], self.stufen)
        for k in ("passend", "grund", "folgeindex"):
            for wert in (-1, 3, True):
                with self.subTest(feld=k, wert=wert), self.assertRaisesRegex(ValueError, "Auswahl"):
                    forschen([dict(self.fälle[0], **{k: wert})] + self.fälle[1:], self.stufen)

    def test_leere_texte_kopierte_hilfe_und_wiederholung(self):
        z = self.fälle[0]
        for k, wert, fehler in (("grenze", "   ", "Text"), ("vorwissen", None, "Text"),
                                ("titel", "Titel\n", "Text"), ("klasse", True, "Fallprofil"),
                                ("darstellung", z["hilfe"], "Hilfen"),
                                ("folgefrage", z["frage"], "Folgeaufgabe")):
            with self.subTest(feld=k), self.assertRaisesRegex(ValueError, fehler):
                forschen([dict(z, **{k: wert})] + self.fälle[1:], self.stufen)

    def test_sprachenfolge_und_nachrichtenpaar(self):
        post = deepcopy(self.post)
        englisch = next(z for z in post if z["fach"] == "englisch" and z["stufe"] == 3)
        englisch["codes"]["BE"] = "FS2E.1.C.1.a"
        with self.assertRaisesRegex(ValueError, "Sprachbezug"):
            sprache(post, self.stufen)
        with self.assertRaisesRegex(ValueError, "Unvollständige"):
            sprache(self.post[:-1], self.stufen)
        with self.assertRaisesRegex(ValueError, "Nachrichtenpaar"):
            sprache([dict(self.post[0], meldungen=self.post[0]["meldungen"][:1])] + self.post[1:], self.stufen)

    def test_doppelte_nachricht_und_verwechselbare_angabe(self):
        post = deepcopy(self.post)
        a, b = post[0]["meldungen"]
        b["ton"] = a["ton"]
        with self.assertRaisesRegex(ValueError, "Doppelte"):
            sprache(post, self.stufen)
        post = deepcopy(self.post)
        teil = post[0]["meldungen"][0]["teile"][0]
        teil["verwechselt"].append(teil["formen"][0].upper())
        with self.assertRaisesRegex(ValueError, "Mehrdeutiger Abschnitt"):
            sprache(post, self.stufen)

    def test_ungueltige_satzrahmen(self):
        for rahmen in ([], None, [{}], [{"anfang": " ", "ende": ""}], [{"anfang": 0, "ende": "dann"}],
                       [{"anfang": "Ich sage", "ende": ""}, {"anfang": "ich  sage", "ende": ""}]):
            post = deepcopy(self.post)
            post[0]["meldungen"][0]["rahmen"] = rahmen
            with self.subTest(rahmen=rahmen), self.assertRaisesRegex(ValueError, "Satzrahmen"):
                sprache(post, self.stufen)


if __name__ == "__main__":
    unittest.main()
