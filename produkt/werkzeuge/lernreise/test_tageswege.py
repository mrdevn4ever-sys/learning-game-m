"""Tageswege zwischen Aufgaben, Stationsregister und eingebauter Fassung prüfen."""
from collections import Counter
import csv
import json
import unittest

from tageswege import DATEI, NACHWEIS, PFAD, QUELLE, laden, lesen, prüfen, quelle, tabelle


class TageswegeTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.wege = laden(QUELLE)
        cls.fragen = laden(PFAD / "freifragen-v1.json")
        cls.orte = lesen()
        cls.ziele = {f["abschnitt"]: f for f in cls.fragen}

    def test_eingebauter_inhalt_und_einzelnachweis(self):
        zeilen = prüfen(self.wege, self.orte, self.fragen)
        self.assertEqual(DATEI.read_bytes(), quelle(self.wege).encode())
        self.assertEqual(NACHWEIS.read_bytes(), tabelle(zeilen).encode())
        # Auch unabhängig von den beiden Schreibroutinen auslesen.
        inhalt = DATEI.read_text(encoding="utf-8").split('#"""', 1)[1].split('"""#', 1)[0]
        self.assertEqual(json.loads(inhalt), self.wege)
        with NACHWEIS.open(encoding="utf-8") as datei:
            tab = list(csv.DictReader(datei, delimiter="\t"))
        self.assertEqual(len(tab), 285)
        self.assertEqual(len({(z["Kanton"], z["Kurzaufgabe"]) for z in tab}), 285)
        self.assertEqual({z["Kurzaufgabe"] for z in tab}, set(self.ziele))
        self.assertEqual(Counter(z["Kanton"] for z in tab), {"LU": 142, "BE": 143})
        for z in tab:
            k = z["Kanton"]
            code = z["Stufencode der Station"]
            eintrag = self.orte[k][code]
            self.assertEqual(z["Klasse"], eintrag["Stationsklasse"])
            self.assertEqual(z["Station"], eintrag["Stationstitel"])
            self.assertEqual(z["Quelle"], eintrag["Quelle"])
            self.assertTrue(z["Quelle"].startswith("https://" + k.lower() + ".lehrplan.ch/"))
            self.assertTrue(all(int(n) > 0 for n in z["PDF-Blatt"].split()))
            self.assertEqual(z["PDF-Blatt"], eintrag["PDF-Blatt"])

    def test_sprachfolge_und_klassenverteilung(self):
        erwartung = {
            "LU": {"englisch": "FS1E", "franzoesisch": "FS2F"},
            "BE": {"englisch": "FS2E", "franzoesisch": "FS1F"},
        }
        zeilen = prüfen(self.wege, self.orte, self.fragen)
        for k, verteilung in [("LU", [20, 20, 24, 25, 27, 26]), ("BE", [20, 20, 24, 26, 27, 26])]:
            klassen = Counter(int(z[1]) for z in zeilen if z[0] == k)
            self.assertEqual(klassen, dict(enumerate(verteilung, 1)))
        for k, stufe, fach, ziel, _, _, code, *_ in zeilen:
            self.assertEqual(ziel.split("-")[:2], [fach, stufe])
            if fach in erwartung[k]:
                präfix = erwartung[k][fach]
                self.assertEqual(code.split(".")[0], präfix)
                self.assertGreaterEqual(int(stufe), 3 if präfix.startswith("FS1") else 5)
            else:
                self.assertFalse(code.startswith("FS"))

    def test_jeder_weg_mit_fremdem_fach_und_unbekannten_kennungen(self):
        for i, z in enumerate(self.wege):
            rest = self.wege[:i] + self.wege[i + 1:]
            fach = "D" if z["code"].startswith("MA.") else "MA"
            fremd = next(w["code"] for w in rest if w["code"].startswith(fach + "."))
            for feld, wert, meldung in [
                ("code", fremd, "Fach"),
                ("code", z["code"] + ".fehlt", "Sprachfolge"),
                ("ziel", z["ziel"] + "-fehlt", "Zuordnung"),
            ]:
                with self.subTest(code=z["code"], feld=feld, wert=wert):
                    with self.assertRaisesRegex(ValueError, meldung):
                        prüfen([{**z, feld: wert}] + rest, self.orte, self.fragen)
            with self.subTest(code=z["code"], feld="Doppelbelegung"):
                with self.assertRaisesRegex(ValueError, "Zuordnung"):
                    prüfen([z, z] + rest[1:], self.orte, self.fragen)

    def test_fehlende_felder_leerstellen_und_doppelte_texte_in_jedem_weg(self):
        for i, z in enumerate(self.wege):
            rest = self.wege[:i] + self.wege[i + 1:]
            for feld in ("ziel", "code", "bruecke", "einstieg", "vergleich", "knacknuss", "weg"):
                ohne = {k: v for k, v in z.items() if k != feld}
                with self.subTest(code=z["code"], fehlt=feld):
                    with self.assertRaisesRegex(ValueError, "Pflichtfelder"):
                        prüfen([ohne] + rest, self.orte, self.fragen)
                if feld in ("ziel", "code"):
                    continue
                for wert in ("", " " + z[feld], z[feld] + " ", self.ziele[z["ziel"]]["frage"]):
                    with self.subTest(code=z["code"], feld=feld, wert=wert):
                        with self.assertRaisesRegex(ValueError, "· " + feld):
                            prüfen([{**z, feld: wert}] + rest, self.orte, self.fragen)
            with self.subTest(code=z["code"], feld="derselbe Beispielweg"):
                with self.assertRaisesRegex(ValueError, "· weg"):
                    prüfen([dict(z, weg=z["vergleich"])] + rest, self.orte, self.fragen)

    def test_jeder_kantonale_eintrag_mit_veraenderter_fundstelle(self):
        anzahl = 0
        for i, z in enumerate(self.wege):
            daten = [z] + self.wege[:i] + self.wege[i + 1:]
            code = z["code"]
            for k, register in self.orte.items():
                if code not in register:
                    continue
                anzahl += 1
                for feld, wert in [
                    ("Kanton", "LU" if k == "BE" else "BE"),
                    ("Stationsklasse", "1" if register[code]["Stationsklasse"] != "1" else "2"),
                    ("Station", "station-" + code + "-v2"),
                    ("Zuordnung", "Nur Vorschlag"),
                    ("Quelle", ""),
                    ("PDF-Blatt", ""),
                ]:
                    orte = {**self.orte, k: {**register, code: {**register[code], feld: wert}}}
                    with self.subTest(kanton=k, code=code, feld=feld):
                        with self.assertRaisesRegex(ValueError, "Station " + z["ziel"]):
                            prüfen(daten, orte, self.fragen)
                ohne = {**self.orte, k: register.copy()}
                del ohne[k][code]
                with self.subTest(kanton=k, fehlt=code):
                    with self.assertRaisesRegex(ValueError, "Sprachfolge"):
                        prüfen(daten, ohne, self.fragen)
        self.assertEqual(anzahl, 285)

    def test_erste_fremdsprache_nicht_im_anderen_kanton(self):
        # Die Zahl der Verweise bleibt beim Verschieben gleich.
        for k, fremd, früh in [("LU", "BE", "FS1E"), ("BE", "LU", "FS1F")]:
            z = next(w for w in self.wege if w["code"].startswith(früh)
                     and w["ziel"].split("-")[1] == "3")
            code = z["code"]
            orte = {ort: register.copy() for ort, register in self.orte.items()}
            orte[fremd][code] = dict(orte[k].pop(code), Kanton=fremd)
            with self.subTest(code=code), self.assertRaisesRegex(ValueError, "Sprachfolge"):
                prüfen(self.wege, orte, self.fragen)

    def test_vertauschte_sprachfolgen_bei_gleichem_angebot(self):
        # Beide Kantone bieten in den Klassen 5 und 6 dieselben Sprachziele an.
        # Ein gleichzeitiger Tausch erhält sogar die Zahl der Wege pro Kanton.
        gemeinsam = {}
        for z in self.wege:
            if z["code"].startswith("FS") and z["ziel"].split("-")[1] in ("5", "6"):
                gemeinsam.setdefault(z["ziel"], []).append(z["code"])
        self.assertEqual(len(gemeinsam), 8)
        for ziel, codes in gemeinsam.items():
            with self.subTest(ziel=ziel):
                self.assertEqual(len(codes), 2)
                lu, be = sorted(codes, key=lambda c: c in self.orte["BE"])
                orte = {ort: register.copy() for ort, register in self.orte.items()}
                orte["LU"][be] = dict(orte["BE"].pop(be), Kanton="LU")
                orte["BE"][lu] = dict(orte["LU"].pop(lu), Kanton="BE")
                self.assertEqual([len(orte[k]) for k in ("LU", "BE")], [1281, 1281])
                with self.assertRaisesRegex(ValueError, "Sprachfolge " + ziel):
                    prüfen(self.wege, orte, self.fragen)

    def test_datenmenge_grenzen_und_steuerzeichen(self):
        with self.assertRaisesRegex(ValueError, "155 Tageswege"):
            prüfen(self.wege[:-1], self.orte, self.fragen)
        with self.assertRaisesRegex(ValueError, "Kurzaufgaben"):
            prüfen(self.wege, self.orte, self.fragen[:-1])
        for wort in ["x" * 11, "x" * 181, "Zwei\tSpalten im Text", "Mit\nZeilenumbruch", "Eine Adresse mit @"]:
            with self.subTest(wort=wort), self.assertRaisesRegex(ValueError, "· einstieg"):
                prüfen([dict(self.wege[0], einstieg=wort)] + self.wege[1:], self.orte, self.fragen)
