import unittest
from copy import deepcopy
from eingabebeleg import prüfen


class EingabebelegTests(unittest.TestCase):
    def setUp(self):
        self.soll = dict(fälle=2, plan="a", soll="b", nachher=dict(
            ausgabe="c", sollIst={"heft": {"passt/passt": 1, "offen/offen": 1}},
            zähler={"anderesUrteil": 0}))
        alt = dict(sollIst={"heft": {"passt/offen": 1, "offen/offen": 1}}, zähler={"anderesUrteil": 1})
        self.beleg = {"messung": {**deepcopy(self.soll), "vorher": alt}}

    def test_vorgaenger_mit_anderer_entscheidung_bleibt_erkennbar(self):
        self.assertEqual(prüfen(self.soll, self.beleg), "c")

    def test_anderer_plan_oder_verschobene_entscheidung(self):
        for feld in ("plan", "soll", "fälle", "nachher"):
            with self.subTest(feld=feld), self.assertRaises(ValueError):
                b = deepcopy(self.beleg)
                b["messung"][feld] = "anders"
                prüfen(self.soll, b)

    def test_falscher_nenner_oder_falscher_typ(self):
        for feld, wert in [("passt/offen", True), ("offen/offen", 2), ("passt/passt", 1), ("passt/ja", 1)]:
            with self.subTest(feld=feld), self.assertRaises(ValueError):
                b = deepcopy(self.beleg)
                b["messung"]["vorher"]["sollIst"]["heft"][feld] = wert
                prüfen(self.soll, b)

    def test_vertauschte_urteile_bei_gleicher_summe(self):
        for version in ("vorher", "nachher"):
            with self.subTest(version=version), self.assertRaises(ValueError):
                b = deepcopy(self.beleg)
                b["messung"][version]["sollIst"]["heft"] = {"passt/offen": 1, "offen/passt": 1}
                prüfen(self.soll, b)
