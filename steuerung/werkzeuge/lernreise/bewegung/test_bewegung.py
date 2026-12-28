import json
import math
import tempfile
import unittest
from pathlib import Path
from bewegung import PROFIL, bewegung, eindeutig, laden, messen, schreiben
from pruefen import auswerten, sollwerte


class BewegungsTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.faelle = [(*k, v) for k, v in sollwerte().items()]
        cls.antworten = [z[-1] for z in cls.faelle]

    def test_umfang(self):
        x = auswerten(self.faelle, self.antworten)
        self.assertEqual(x["umfang"], 2448)
        self.assertEqual(x["kontextPaare"], 48)
        self.assertEqual(x["fehler"], [])
        for gruppe, n in {"ziffer": 480, "gemischt": 720, "folge": 288, "gegen": 384,
                          "leer": 48, "luecke": 96, "gesperrt": 240, "spiegel": 96, "kontext": 96}.items():
            self.assertEqual(sum(x["gruppen"][gruppe].values()), n)

    def test_matrix_bleibt_vollstaendig(self):
        f = self.faelle
        a = self.antworten
        for menge, werte in ((f, a[1:]), (f[:-1], a[:-1]), (f, a + ["_"]),
                            ([f[1]] + f[1:], a), ([(*f[0][:3], "6")] + f[1:], a),
                            ([("neu", *f[0][1:])] + f[1:], a)):
            with self.assertRaises(ValueError):
                auswerten(menge, werte)

    def test_zeichen_und_enthaltungen_nicht_vertauschen(self):
        a = list(self.antworten)
        i = a.index("_")
        a[0], a[1], a[i] = "_", "8", "4"
        x = auswerten(self.faelle, a)
        self.assertEqual(x["gruppen"]["ziffer"]["offen"], 1)
        self.assertEqual(x["gruppen"]["ziffer"]["verwechselt"], 1)
        self.assertEqual(len(x["fehler"]), 2)
        self.assertEqual(x["gruppen"]["gesperrt"]["unerwünscht"], 1)
        for wert in ("", "Z", "1_", "+_", "5 1"):
            a[0] = wert
            with self.assertRaises(ValueError):
                auswerten(self.faelle, a)

    def test_kontext_darf_keinen_einfluss_haben(self):
        a = list(self.antworten)
        i = next(i for i, x in enumerate(self.faelle) if x[1] == "kontext")
        a[i] = "51"
        with self.assertRaises(ValueError):
            auswerten(self.faelle, a)

    def test_weg_und_pausen(self):
        spur = [[0, 0], [22, 0], [22, 37]]
        for tempo in (0.77, 1.30):
            ende, punkt = bewegung(spur, tempo)
            self.assertEqual(punkt(0), (0, 0))
            self.assertEqual(punkt(ende), (22, 37))
            self.assertTrue(any(0 < punkt(ende*i/100)[0] < 22 and 0 < punkt(ende*i/100)[1] < 37
                                for i in range(1, 100)))
        for stil in ("geneigt", "gerade"):
            with self.subTest(stil=stil):
                eins = laden(stil)["1"]
                for p in PROFIL:
                    if p[0] != stil or p[-1] != "durchgehend":
                        continue
                    voll = messen(eins, p)[0]
                    luecke = messen(eins, (*p[:-1], "aussetzer"))[0]
                    self.assertGreater(len(voll), len(luecke))
                    self.assertEqual((voll[0], voll[-1]), (luecke[0], luecke[-1]))
                    self.assertTrue(all(x in voll for x in luecke))

    def test_keine_aufgabe_oder_loesung_im_eingang(self):
        with tempfile.TemporaryDirectory() as name:
            datei = Path(name) / "spuren"
            liste, _ = schreiben(datei)
            paar = None
            with datei.open() as f:
                for fall, roh in zip(liste, f, strict=True):
                    obj = json.loads(roh)
                    self.assertEqual(set(obj), {"ziffern", "felder"})
                    self.assertIs(type(obj["ziffern"]), bool)
                    for feld in obj["felder"]:
                        for spur in feld:
                            self.assertTrue(all(len(p) == 3 and all(map(math.isfinite, p)) for p in spur))
                    if fall[1] == "kontext":
                        if fall[2] == "3x5":
                            paar = roh
                        else:
                            self.assertEqual(paar, roh)
                            paar = None
            self.assertIsNone(paar)

    def test_keine_doppelten_formen(self):
        with self.assertRaises(ValueError):
            eindeutig([("1", []), ("1", [])])


if __name__ == "__main__":
    unittest.main()
