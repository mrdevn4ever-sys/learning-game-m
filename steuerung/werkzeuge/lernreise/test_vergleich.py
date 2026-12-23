"""Offene Gegenproben zum Änderungsvergleich. Keine Freigabeprüfung."""
from copy import deepcopy
import json
from pathlib import Path
import unittest

import vergleich as v


class Inventarvergleich(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.stand = json.loads(Path(__file__).with_name("stand-20.json").read_text(encoding="utf-8"))
        cls.basis = json.loads(v.git("show", v.BASIS + ":" + v.VERTRAG))["tests"]
        cls.heft = v.definitionen(v.dateien(v.HEFT))
        cls.neu = v.definitionen(v.dateien(cls.stand["quelle"]))

    def test_echter_stand_ohne_freigabe(self):
        bericht = v.bericht(self.stand["quelle"])
        self.assertEqual(bericht, self.stand)
        self.assertIs(bericht["freigegeben"], False)
        self.assertIs(bericht["mergeberechtigt"], False)

    def test_sprachsitzung_mit_unveraenderten_tests(self):
        neu = json.loads(Path(__file__).with_name("stand-21.json").read_text(encoding="utf-8"))
        self.assertEqual(v.bericht(neu["quelle"]), neu)
        self.assertEqual(neu["tests"], self.stand["tests"])
        vorher = v.dateien(self.stand["quelle"])
        nachher = v.dateien(neu["quelle"])
        delta = {p for p in vorher.keys() | nachher.keys() if vorher.get(p) != nachher.get(p)}
        self.assertEqual(delta, {
            "produkt/App/Chnobel/Views/LeseprobeView.swift",
            "produkt/App/Chnobel/Views/LernreiseView.swift",
        })

    def test_klassenrunde_bleibt_nachpruefbar(self):
        stand = json.loads(Path(__file__).with_name("stand-19.json").read_text(encoding="utf-8"))
        self.assertEqual(v.bericht(stand["quelle"]), stand)

    def test_fehlende_identitaet_trotz_angepasster_anzahl(self):
        neu = deepcopy(self.neu)
        neu["ui"]["definitions"].remove(self.heft["ui"]["definitions"][0])
        neu["ui"]["expected"] -= 1
        with self.assertRaisesRegex(ValueError, "Frühere Identität"):
            v.abgleich(self.basis, self.heft, neu)

    def test_veraenderte_definition_trotz_gleichem_namen(self):
        neu = deepcopy(self.neu)
        neu["swiftdata"]["definitions"][0]["definitionSha256"] = "0" * 64
        with self.assertRaisesRegex(ValueError, "früheren Heftprüfung"):
            v.abgleich(self.basis, self.heft, neu)

    def test_historischer_unterschied_bleibt_erkennbar(self):
        basis = deepcopy(self.basis)
        basis["packages"]["definitions"][0]["definitionSha256"] = "0" * 64
        with self.assertRaisesRegex(ValueError, "historische"):
            v.abgleich(basis, self.heft, self.neu)

    def test_doppelter_test(self):
        neu = deepcopy(self.neu)
        neu["packages"]["definitions"][1] = neu["packages"]["definitions"][0]
        with self.assertRaisesRegex(ValueError, "Doppelte"):
            v.abgleich(self.basis, self.heft, neu)

    def test_fehlt_eine_gruppe(self):
        neu = deepcopy(self.neu)
        del neu["swiftdata"]
        with self.assertRaisesRegex(ValueError, "Prüfgruppe"):
            v.abgleich(self.basis, self.heft, neu)

    def test_nur_fester_commit(self):
        for ausdruck in ["HEAD", "refs/heads/main", "b8580c2", "z" * 40]:
            with self.subTest(ausdruck=ausdruck), self.assertRaisesRegex(ValueError, "Commit"):
                v.bericht(ausdruck)
