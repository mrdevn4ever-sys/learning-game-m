from copy import deepcopy
import unittest

import sprachstationen as l


class Sprachstationen(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.gruppen = [l.laden(q) for q in l.QUELLEN]
        cls.stufen = l.laden(l.STUFEN)["eintraege"]

    def test_daten_und_einbettungen(self):
        self.assertEqual(len(l.daten()), 201)
        for k, ziel in l.ZIELE.items():
            self.assertEqual(l.erzeugen(k).encode(), ziel.read_bytes())

    def test_etiketten_und_kontrollreihe_behalten_die_vorlage(self):
        karten = {s["code"]: s for s in self.gruppen[1]}
        tee = karten["FS1F.5.E.1.a"]
        formen = tee["impuls"].removesuffix(".").replace(" et ", ", ").split(", ")
        self.assertEqual(formen, ["Du thé", "du miel", "de l’eau"])
        self.assertIn("«" + formen[0] + "»", tee["schritt"])
        for ausdruck in formen:
            self.assertIn("«" + ausdruck + "»", tee["beispiel"])
        reihe = karten["FS1F.5.E.2.b"]
        self.assertIn("«" + reihe["impuls"] + "»", reihe["beispiel"])

    def test_buchstaben_an_allen_stellen_und_wortabstaende(self):
        karten = {s["code"]: s for g in self.gruppen for s in g}
        reim = karten["FS1F.2.A.2.a"]
        for wort in ["baleine", "fontaine"]:
            self.assertIn(wort, reim["impuls"])
            self.assertIn("«" + wort[-4:] + "»", reim["beispiel"])
        kreis = karten["FS2F.5.E.2.a"]
        self.assertEqual(kreis["impuls"].count("c"), 2)
        self.assertEqual(kreis["impuls"].count("ç"), 2)
        for spur in ("«ç» vor «o»", "«c» vor «e»", "vor «l»", "wie K"):
            self.assertIn(spur, kreis["beispiel"])
        spiel = karten["FS2E.5.E.1.a"]
        namen = [s.removeprefix("A ") for s in spiel["impuls"].removesuffix(".").split(". ")]
        self.assertEqual([len(s.split()) for s in namen], [1, 2, 1])
        for name in namen[:2]:
            self.assertIn("«" + name + "»", spiel["schritt"])

    def test_lesebeleg_und_offene_angaben_trennen(self):
        karten = {s["code"]: s for g in self.gruppen for s in g}
        toast = karten["FS1E.6.A.1.c"]
        self.assertNotIn("breakfast", toast["impuls"].lower())
        self.assertIn("Titel", toast["auftrag"])
        self.assertIn("steht nicht, wann", toast["beispiel"])
        self.assertIn("anderen Fahrgäste leise sind, bleibt offen", karten["FS1E.6.C.1.b"]["pruefen"])
        tier = karten["FS2F.2.A.1.c"]
        self.assertIn("Il aime les concombres", tier["impuls"])
        self.assertNotIn("Lieblingsgemüse", tier["auftrag"])
        self.assertIn("am liebsten mag, verrät der Text nicht", tier["beispiel"])
        programm = karten["FS2F.2.B.1.a"]
        for zeit in ("à midi", "à deux heures", "à quatre heures"):
            self.assertIn(zeit, programm["impuls"].lower())
        self.assertIn("drei Zeiten", programm["beispiel"])
        self.assertIn("«à deux heures»", programm["beispiel"])

    def test_auftraege_und_loesungen_der_sprachstationen(self):
        karten = {s["code"]: s for g in self.gruppen for s in g}
        tiere = karten["FS2F.4.C.1.a"]
        self.assertIn("Wähle die zwei", tiere["wechsel"])
        self.assertIn("«Lapin, soir»", tiere["pruefen"])
        self.assertIn("«Jardin»", tiere["pruefen"])
        kuchen = karten["FS2F.5.B.2.b"]
        for feld in ["auftrag", "beispiel"]:
            self.assertIn("la tarte aux fruits", kuchen[feld])
        orte = karten["FS1E.5.D.1.b"]
        for ort in ("on the desk", "in the bag"):
            self.assertIn(ort, orte["wechsel"])
            self.assertIn(ort, orte["pruefen"])
        for code, beleg in [("FS2E.2.A.2.a", "«Drip» dreimal"), ("FS2F.5.E.1.b", "hinter «caché»")]:
            karte = karten[code]
            self.assertIn(beleg, karte["warum"])
            antwort = karte["antworten"][karte["richtig"]]
            if code.startswith("FS2E"):
                self.assertEqual(antwort.lower().count("drip"), 3)
            else:
                self.assertTrue(l.form(antwort).endswith("caché?"))

    def falsch(self, i, **änderung):
        kopie = deepcopy(self.gruppen)
        kopie[i][0].update(änderung)
        with self.assertRaises(ValueError):
            l.prüfen(kopie, self.stufen)

    def test_kanton_und_sprache(self):
        for i in range(4):
            self.falsch(i, code=self.gruppen[(i + 1) % 4][0]["code"])

    def test_klassen_einschliesslich_orientierung(self):
        for i in range(4):
            self.falsch(i, klasse=6 if i < 2 else 4)
            self.falsch(i, klasse=True)

    def test_fremde_und_doppelte_codes(self):
        self.falsch(0, code="FS1E.1.C.1.a")
        self.falsch(1, code=self.gruppen[1][1]["code"])
        self.falsch(2, code="FS2E.6.C.1.y")

    def test_originalquellen_und_seiten(self):
        for k in l.PROFILE:
            for feld, fehler in [("kanton", "XY"), ("url", "x"), ("ausgabe", "2022"), ("seiten", [0])]:
                d = deepcopy(self.stufen)
                next(i for i in d if i["code"].startswith(k))[feld] = fehler
                with self.assertRaises(ValueError):
                    l.stufenindex(k, d)

    def test_wortkarte_braucht_einen_ausdruck_aus_dem_text(self):
        self.falsch(0, wort="NotThisToken")
        self.falsch(1, sinn="")
        self.falsch(2, wort="«Hello»")
        self.falsch(3, impuls="«Bonjour»")

    def test_varianten_und_gegenwerte(self):
        self.falsch(0, zielsprache=1)
        self.falsch(0, richtig=False)
        self.falsch(0, varianten="Ein Wort")
        self.falsch(0, varianten=self.gruppen[0][0]["antworten"])
        self.falsch(0, antworten=["l’école", "l'école"])
        self.falsch(0, antworten=["Tu viens ?", "Tu viens?"])
        self.falsch(0, antworten=["36", "37"])
        self.falsch(0, antworten=["Cafe\u0301", "Café"])
        self.assertNotEqual(l.form("tu viens ?"), l.form("Tu viens."))
        self.assertNotEqual(l.form("l'école"), l.form("l'ecole"))

    def test_begrenzte_ausgaben(self):
        self.falsch(0, varianten=["é" * 301])
        self.falsch(0, antworten=["a", "\u2066b"])
        self.falsch(0, frage="Was heisst «hi?")
        self.falsch(1, tipp="«A «B» C»")
        self.falsch(2, wissen="Lies auf https://example.invalid weiter.")
        self.falsch(3, beispiel="ich@example.invalid")
        self.falsch(3, wechsel="Ein \\#(Ausdruck)")

    def test_nur_eigenstaendige_aufgaben(self):
        for k in ("titel", "impuls", "frage", "auftrag", "wechsel"):
            self.falsch(2, **{k: self.gruppen[0][0][k]})
        self.falsch(0, tipp=self.gruppen[0][0]["schritt"])

    def test_fehlende_gruppe_oder_aufgabe(self):
        for anzahl in range(4):
            with self.assertRaises(ValueError):
                l.prüfen(self.gruppen[:anzahl], self.stufen)
            kopie = deepcopy(self.gruppen)
            kopie[anzahl].pop()
            with self.assertRaises(ValueError):
                l.prüfen(kopie, self.stufen)
